// ZUSAIR.m — AI tự trả lời (nhà cung cấp tương thích OpenAI, key trong Keychain). Port vào ZUS 1.4.26 từ ZolaRK 1.0.0 (FadedRK), đã thích ứng: giao diện tiếng Việt, công tắc + log qua cầu nối ZUS, cấu hình mở từ bảng ZUS.
#import "ZUSModBridge.h"
#import <Security/Security.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <os/lock.h>

static NSString * const ZUSAIRKeychainService = @"com.anhdang.zalounseen.aireply";
static NSString * const ZUSAIRTestPromptText = @"Xin chào, hãy giới thiệu ngắn gọn về bản thân bạn.";
static NSTimeInterval const ZUSAIRBootGraceSeconds = 5.0;
static NSTimeInterval const ZUSAIRMaxMessageAgeSeconds = 60.0;
static NSTimeInterval const ZUSAIRDefaultDebounceSeconds = 3.0;
static NSUInteger const ZUSAIRMaxDedupIds = 500;

#pragma mark - Global Runtime State

static os_unfair_lock ZUSAIRStateLock = OS_UNFAIR_LOCK_INIT;
static NSMutableDictionary *ZUSAIRConfig = nil;
static NSMutableOrderedSet<NSString *> *ZUSAIRProcessedMsgIds = nil;
static NSMutableDictionary<NSString *, dispatch_block_t> *ZUSAIRPendingTimers = nil;
static NSMutableDictionary<NSString *, NSMutableArray<NSString *> *> *ZUSAIRPendingTexts = nil;
static NSMutableDictionary<NSString *, NSNumber *> *ZUSAIRPendingGroupFlags = nil;
static NSMutableSet<NSString *> *ZUSAIRInFlightThreads = nil;
static NSTimeInterval ZUSAIRBootTimestamp = 0;
static BOOL ZUSAIRInstalled = NO;
static NSString *ZUSAIRLastEventStatus = nil;

static void (*ZUSAIROrigInsertIncomingMsg)(id, SEL, id, id) = NULL;
static void (*ZUSAIROrigAddChat)(id, SEL, id, id, BOOL, NSInteger, id, id) = NULL;
static void (*ZUSAIROrigAddChats)(id, SEL, id, id, BOOL, NSInteger, id, id) = NULL;

// Công tắc tổng của tính năng do bảng ZUS sở hữu (cầu nối ZUSMod*) —
// mọi móc phát hiện và toàn bộ đường trả lời phải thoát sớm ngay khi tắt.
static BOOL ZUSAIRIsEnabled(void) {
    return ZUSModEnabled(ZUSModFeatureAI);
}

static void ZUSAIRRecordStatus(NSString *msg) {
    if (!msg.length) return;
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [NSDateFormatter new];
        fmt.dateFormat = @"HH:mm:ss";
    });
    NSString *line = [NSString stringWithFormat:@"[%@] %@", [fmt stringFromDate:[NSDate date]], msg];
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIRLastEventStatus = line;
    os_unfair_lock_unlock(&ZUSAIRStateLock);
    ZUSModLog(@"AI: %@", line);
}

static NSString *ZUSAIRGetLastStatus(void) {
    os_unfair_lock_lock(&ZUSAIRStateLock);
    NSString *copy = [ZUSAIRLastEventStatus copy];
    os_unfair_lock_unlock(&ZUSAIRStateLock);
    return copy;
}

#pragma mark - Safe ObjC Runtime Helpers

static id ZUSAIRSafeKVC(id obj, NSString *key) {
    if (!obj || !key.length) return nil;
    @try {
        return [obj valueForKey:key];
    } @catch (__unused NSException *e) {
        return nil;
    }
}

static NSString *ZUSAIRStringVal(id val) {
    if (!val || val == [NSNull null]) return nil;
    if ([val isKindOfClass:[NSString class]]) return (NSString *)val;
    if ([val respondsToSelector:@selector(stringValue)]) {
        @try {
            return [val stringValue];
        } @catch (__unused NSException *e) {
            return nil;
        }
    }
    return nil;
}

static BOOL ZUSAIRBoolSel(id obj, const char *selName) {
    if (!obj) return NO;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return NO;
    return ((BOOL (*)(id, SEL))objc_msgSend)(obj, sel);
}

static NSUInteger ZUSAIRUIntSel(id obj, const char *selName) {
    if (!obj) return 0;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return 0;
    return ((NSUInteger (*)(id, SEL))objc_msgSend)(obj, sel);
}

static double ZUSAIRDoubleSel(id obj, const char *selName) {
    if (!obj) return 0.0;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return 0.0;
    return ((double (*)(id, SEL))objc_msgSend)(obj, sel);
}

static id ZUSAIRIdSel(id obj, const char *selName) {
    if (!obj) return nil;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return nil;
    return ((id (*)(id, SEL))objc_msgSend)(obj, sel);
}

static double ZUSAIRNormalizeTimestamp(double rawTs) {
    if (rawTs > 100000000000.0) {
        return rawTs / 1000.0;
    }
    return rawTs;
}

static NSString *ZUSAIRMessageIdString(id chat) {
    if (!chat) return nil;
    id midObj = ZUSAIRIdSel(chat, "messageId");
    if (midObj) {
        NSString *s = ZUSAIRStringVal(midObj);
        if (s.length) return s;
        NSString *ck = ZUSAIRStringVal(ZUSAIRIdSel(midObj, "composeKey"));
        if (ck.length) return ck;
    }
    NSString *gid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "globalIdStr"));
    if (gid.length && ![gid isEqualToString:@"0"]) return gid;
    NSString *cid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "clientIdStr"));
    if (cid.length && ![cid isEqualToString:@"0"]) return cid;

    SEL gidSel = sel_registerName("globalId");
    SEL cidSel = sel_registerName("clientId");
    long long g = [chat respondsToSelector:gidSel] ? ((long long (*)(id, SEL))objc_msgSend)(chat, gidSel) : 0;
    long long c = [chat respondsToSelector:cidSel] ? ((long long (*)(id, SEL))objc_msgSend)(chat, cidSel) : 0;
    if (g != 0 || c != 0) {
        return [NSString stringWithFormat:@"%lld_%lld", g, c];
    }
    return nil;
}

#pragma mark - Keychain Storage (API Keys Never Written to Plist)

static NSMutableDictionary *ZUSAIRKeychainBaseQuery(NSString *providerId) {
    return [@{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: ZUSAIRKeychainService,
        (__bridge id)kSecAttrAccount: providerId ?: @"",
    } mutableCopy];
}

static BOOL ZUSAIRKeychainSaveKey(NSString *providerId, NSString *apiKey) {
    if (!providerId.length) return NO;
    NSString *trimmed = [apiKey stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableDictionary *query = ZUSAIRKeychainBaseQuery(providerId);
    SecItemDelete((__bridge CFDictionaryRef)query);
    if (!trimmed.length) return YES;

    NSData *keyData = [trimmed dataUsingEncoding:NSUTF8StringEncoding];
    query[(__bridge id)kSecValueData] = keyData;
    query[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleAfterFirstUnlock;
    OSStatus status = SecItemAdd((__bridge CFDictionaryRef)query, NULL);
    return (status == errSecSuccess);
}

static NSString *ZUSAIRKeychainLoadKey(NSString *providerId) {
    if (!providerId.length) return nil;
    NSMutableDictionary *query = ZUSAIRKeychainBaseQuery(providerId);
    query[(__bridge id)kSecReturnData] = @YES;
    query[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitOne;

    CFTypeRef result = NULL;
    OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
    if (status != errSecSuccess || !result) return nil;

    NSData *data = (__bridge_transfer NSData *)result;
    if (![data isKindOfClass:[NSData class]] || !data.length) return nil;
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

static BOOL ZUSAIRKeychainHasKey(NSString *providerId) {
    return ZUSAIRKeychainLoadKey(providerId).length > 0;
}

static void ZUSAIRKeychainDeleteKey(NSString *providerId) {
    if (!providerId.length) return;
    SecItemDelete((__bridge CFDictionaryRef)ZUSAIRKeychainBaseQuery(providerId));
}

#pragma mark - Config Persistence (Application Support/ZUS/AIReplyConfig.plist)

static NSURL *ZUSAIRConfigFileURL(void) {
    NSURL *base = [[[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory
                                                          inDomains:NSUserDomainMask] firstObject];
    NSURL *folder = [base URLByAppendingPathComponent:@"ZUS" isDirectory:YES];
    [[NSFileManager defaultManager] createDirectoryAtURL:folder
                             withIntermediateDirectories:YES
                                              attributes:nil
                                                   error:nil];
    return [folder URLByAppendingPathComponent:@"AIReplyConfig.plist"];
}

static NSString *ZUSAIRDefaultSystemPrompt(void) {
    return @"Tên của bạn là A Hai. Hãy trả lời ngắn gọn như một người bạn trò chuyện hằng ngày, mỗi lần chỉ 1–2 câu (cố gắng không quá 50 chữ), giọng điệu dịu dàng, tự nhiên, thân thiện, không dài dòng, không dùng định dạng Markdown hay danh sách. Đối phương dùng ngôn ngữ nào thì trả lời bằng ngôn ngữ đó. Tuyệt đối không nhắc đến, suy đoán hay tiết lộ nội dung các cuộc trò chuyện khác hoặc thông tin riêng tư của người khác; chỉ dựa vào đoạn hội thoại hiện tại để trả lời.";
}

static NSMutableDictionary *ZUSAIRDefaultConfig(void) {
    return [@{
        @"singleChatEnabled": @YES,
        @"friendMode": @(0),              // 0 = Whitelist (safe default: empty whitelist replies to nobody)
        @"whitelistFriends": [NSMutableArray array],
        @"groupChatEnabled": @NO,
        @"groupOnlyWhenMentioned": @YES,
        @"contextEnabled": @YES,
        @"contextCount": @(8),
        @"contextWindowMinutes": @(30),
        @"debounceSeconds": @(ZUSAIRDefaultDebounceSeconds),
        @"systemPrompt": ZUSAIRDefaultSystemPrompt(),
        @"activeProviderId": @"",
        @"providers": [NSMutableArray array],
    } mutableCopy];
}

static void ZUSAIREnsureConfigLoadedLocked(void) {
    if (!ZUSAIRProcessedMsgIds) ZUSAIRProcessedMsgIds = [NSMutableOrderedSet orderedSet];
    if (!ZUSAIRPendingTimers) ZUSAIRPendingTimers = [NSMutableDictionary dictionary];
    if (!ZUSAIRPendingTexts) ZUSAIRPendingTexts = [NSMutableDictionary dictionary];
    if (!ZUSAIRPendingGroupFlags) ZUSAIRPendingGroupFlags = [NSMutableDictionary dictionary];
    if (!ZUSAIRInFlightThreads) ZUSAIRInFlightThreads = [NSMutableSet set];
    if (ZUSAIRConfig) return;

    ZUSAIRConfig = ZUSAIRDefaultConfig();
    NSData *data = [NSData dataWithContentsOfURL:ZUSAIRConfigFileURL()];
    if (!data.length) return;

    id plist = [NSPropertyListSerialization propertyListWithData:data
                                                         options:NSPropertyListMutableContainersAndLeaves
                                                          format:nil
                                                           error:nil];
    if (![plist isKindOfClass:[NSDictionary class]]) return;

    NSDictionary *loaded = (NSDictionary *)plist;
    for (NSString *k in loaded) {
        ZUSAIRConfig[k] = loaded[k];
    }
    if (![ZUSAIRConfig[@"providers"] isKindOfClass:[NSMutableArray class]]) {
        ZUSAIRConfig[@"providers"] = [NSMutableArray arrayWithArray:([ZUSAIRConfig[@"providers"] isKindOfClass:[NSArray class]] ? ZUSAIRConfig[@"providers"] : @[])];
    }
    if (![ZUSAIRConfig[@"whitelistFriends"] isKindOfClass:[NSMutableArray class]]) {
        ZUSAIRConfig[@"whitelistFriends"] = [NSMutableArray arrayWithArray:([ZUSAIRConfig[@"whitelistFriends"] isKindOfClass:[NSArray class]] ? ZUSAIRConfig[@"whitelistFriends"] : @[])];
    }
}

static void ZUSAIRPersistConfigLocked(void) {
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:ZUSAIRConfig
                                                              format:NSPropertyListBinaryFormat_v1_0
                                                             options:0
                                                               error:nil];
    if (data) {
        [data writeToURL:ZUSAIRConfigFileURL() atomically:YES];
    }
}

static id ZUSAIRGetConfigValue(NSString *key) {
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    id val = ZUSAIRConfig[key];
    id copyVal = [val respondsToSelector:@selector(copy)] ? [val copy] : val;
    os_unfair_lock_unlock(&ZUSAIRStateLock);
    return copyVal;
}

static void ZUSAIRSetConfigValue(NSString *key, id val) {
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    if (val) {
        ZUSAIRConfig[key] = val;
    } else {
        [ZUSAIRConfig removeObjectForKey:key];
    }
    ZUSAIRPersistConfigLocked();
    os_unfair_lock_unlock(&ZUSAIRStateLock);
}

static NSArray<NSDictionary *> *ZUSAIRProvidersSnapshot(void) {
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    NSMutableArray<NSDictionary *> *res = [NSMutableArray array];
    for (id item in ZUSAIRConfig[@"providers"]) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [res addObject:[item copy]];
        }
    }
    os_unfair_lock_unlock(&ZUSAIRStateLock);
    return res;
}

static void ZUSAIRUpsertProvider(NSDictionary *providerDict, NSString *newApiKeyOrNil) {
    NSString *pid = ZUSAIRStringVal(providerDict[@"id"]);
    if (!pid.length) return;

    BOOL updatedKey = (newApiKeyOrNil && [newApiKeyOrNil stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].length > 0);
    if (updatedKey) {
        ZUSAIRKeychainSaveKey(pid, newApiKeyOrNil);
    }

    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    NSMutableArray *providers = ZUSAIRConfig[@"providers"];
    NSMutableDictionary *mutable = [providerDict mutableCopy];
    if (updatedKey) {
        mutable[@"authPaused"] = @NO;
        mutable[@"lastError"] = @"";
    }

    NSInteger existingIdx = NSNotFound;
    for (NSInteger i = 0; i < (NSInteger)providers.count; i++) {
        if ([ZUSAIRStringVal(providers[i][@"id"]) isEqualToString:pid]) {
            existingIdx = i;
            break;
        }
    }
    if (existingIdx != NSNotFound) {
        providers[existingIdx] = mutable;
    } else {
        [providers addObject:mutable];
    }

    NSString *activeId = ZUSAIRStringVal(ZUSAIRConfig[@"activeProviderId"]);
    if (!activeId.length) {
        ZUSAIRConfig[@"activeProviderId"] = pid;
    }
    ZUSAIRPersistConfigLocked();
    os_unfair_lock_unlock(&ZUSAIRStateLock);
}

static void ZUSAIRDeleteProvider(NSString *providerId) {
    if (!providerId.length) return;
    ZUSAIRKeychainDeleteKey(providerId);

    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    NSMutableArray *providers = ZUSAIRConfig[@"providers"];
    for (NSInteger i = (NSInteger)providers.count - 1; i >= 0; i--) {
        if ([ZUSAIRStringVal(providers[i][@"id"]) isEqualToString:providerId]) {
            [providers removeObjectAtIndex:i];
        }
    }
    if ([ZUSAIRStringVal(ZUSAIRConfig[@"activeProviderId"]) isEqualToString:providerId]) {
        ZUSAIRConfig[@"activeProviderId"] = providers.count > 0 ? (ZUSAIRStringVal(providers[0][@"id"]) ?: @"") : @"";
    }
    ZUSAIRPersistConfigLocked();
    os_unfair_lock_unlock(&ZUSAIRStateLock);
}

static void ZUSAIRUpdateProviderStatus(NSString *providerId, NSNumber *authPausedOrNil, NSString *lastError) {
    if (!providerId.length) return;
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    NSMutableArray *providers = ZUSAIRConfig[@"providers"];
    for (NSInteger i = 0; i < (NSInteger)providers.count; i++) {
        if ([ZUSAIRStringVal(providers[i][@"id"]) isEqualToString:providerId]) {
            NSMutableDictionary *m = [providers[i] mutableCopy];
            if (authPausedOrNil != nil) {
                m[@"authPaused"] = authPausedOrNil;
            }
            m[@"lastError"] = lastError ?: @"";
            providers[i] = m;
            ZUSAIRPersistConfigLocked();
            break;
        }
    }
    os_unfair_lock_unlock(&ZUSAIRStateLock);
}

#pragma mark - URL Normalization & OpenAI-Compatible Client

static NSURL *ZUSAIRCompletionsURLFromBase(NSString *rawURL) {
    NSString *s = [rawURL stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!s.length) return nil;
    if (![s hasPrefix:@"http://"] && ![s hasPrefix:@"https://"]) {
        s = [@"https://" stringByAppendingString:s];
    }
    while ([s hasSuffix:@"/"]) {
        s = [s substringToIndex:s.length - 1];
    }

    NSString *lower = s.lowercaseString;
    if ([lower hasSuffix:@"/chat/completions"]) {
        return [NSURL URLWithString:s];
    }
    if ([lower hasSuffix:@"/v1"] || [lower hasSuffix:@"/v1beta"] ||
        [lower hasSuffix:@"/v2"] || [lower hasSuffix:@"/v3"] || [lower hasSuffix:@"/v4"]) {
        return [NSURL URLWithString:[s stringByAppendingString:@"/chat/completions"]];
    }
    return [NSURL URLWithString:[s stringByAppendingString:@"/v1/chat/completions"]];
}

typedef void (^ZUSAIRCompletionHandler)(NSString * _Nullable replyText, NSInteger httpStatus, NSString * _Nullable errorMsg, NSTimeInterval elapsedSec);

static void ZUSAIRRequestSingleProvider(NSDictionary *provider,
                                        NSArray<NSDictionary *> *messages,
                                        ZUSAIRCompletionHandler completion) {
    CFTimeInterval start = CACurrentMediaTime();
    NSString *pid = ZUSAIRStringVal(provider[@"id"]);
    NSString *baseURL = ZUSAIRStringVal(provider[@"baseURL"]);
    NSString *model = ZUSAIRStringVal(provider[@"model"]);
    NSString *apiKey = ZUSAIRKeychainLoadKey(pid);

    NSURL *endpoint = ZUSAIRCompletionsURLFromBase(baseURL);
    if (!endpoint) {
        if (completion) completion(nil, 0, @"URL API không hợp lệ", 0);
        return;
    }
    if (!model.length) {
        if (completion) completion(nil, 0, @"Tên mô hình trống", 0);
        return;
    }
    if (!apiKey.length) {
        if (completion) completion(nil, 401, @"Chưa cấu hình API Key", 0);
        return;
    }

    NSDictionary *body = @{
        @"model": model,
        @"messages": messages ?: @[],
        @"stream": @NO,
    };
    NSError *jsonErr = nil;
    NSData *bodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:&jsonErr];
    if (!bodyData) {
        if (completion) completion(nil, 0, jsonErr.localizedDescription ?: @"JSON encode failed", 0);
        return;
    }

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:endpoint];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 25.0;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [req setValue:[NSString stringWithFormat:@"Bearer %@", apiKey] forHTTPHeaderField:@"Authorization"];
    req.HTTPBody = bodyData;

    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSTimeInterval elapsed = CACurrentMediaTime() - start;
        NSInteger statusCode = [response isKindOfClass:[NSHTTPURLResponse class]] ? ((NSHTTPURLResponse *)response).statusCode : 0;

        if (error) {
            if (completion) completion(nil, statusCode, error.localizedDescription ?: @"Network error", elapsed);
            return;
        }

        id parsed = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;

        if (statusCode < 200 || statusCode >= 300) {
            NSString *serverMsg = nil;
            if ([parsed isKindOfClass:[NSDictionary class]]) {
                id errObj = parsed[@"error"];
                if ([errObj isKindOfClass:[NSDictionary class]]) {
                    serverMsg = ZUSAIRStringVal(errObj[@"message"]);
                } else {
                    serverMsg = ZUSAIRStringVal(errObj) ?: ZUSAIRStringVal(parsed[@"message"]);
                }
            }
            if (!serverMsg.length && data.length) {
                NSString *raw = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                if (raw.length > 180) raw = [[raw substringToIndex:180] stringByAppendingString:@"..."];
                serverMsg = raw;
            }
            NSString *errDesc = serverMsg.length
                ? [NSString stringWithFormat:@"HTTP %ld: %@", (long)statusCode, serverMsg]
                : [NSString stringWithFormat:@"HTTP %ld", (long)statusCode];
            if (completion) completion(nil, statusCode, errDesc, elapsed);
            return;
        }

        NSString *content = nil;
        if ([parsed isKindOfClass:[NSDictionary class]]) {
            NSArray *choices = parsed[@"choices"];
            if ([choices isKindOfClass:[NSArray class]] && choices.count > 0) {
                NSDictionary *first = choices[0];
                NSDictionary *msg = [first isKindOfClass:[NSDictionary class]] ? first[@"message"] : nil;
                content = [msg isKindOfClass:[NSDictionary class]] ? ZUSAIRStringVal(msg[@"content"]) : nil;
            }
        }
        content = [content stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (!content.length) {
            if (completion) completion(nil, statusCode, @"Phản hồi AI trống", elapsed);
            return;
        }
        if (completion) completion(content, statusCode, nil, elapsed);
    }];
    [task resume];
}

static NSArray<NSDictionary *> *ZUSAIROrderedFailoverProviders(void) {
    NSArray<NSDictionary *> *all = ZUSAIRProvidersSnapshot();
    NSString *activeId = ZUSAIRStringVal(ZUSAIRGetConfigValue(@"activeProviderId"));
    NSMutableArray<NSDictionary *> *ordered = [NSMutableArray array];

    // Put active provider first if eligible
    for (NSDictionary *p in all) {
        if (![p[@"enabled"] boolValue] || [p[@"authPaused"] boolValue]) continue;
        if ([ZUSAIRStringVal(p[@"id"]) isEqualToString:activeId]) {
            [ordered addObject:p];
            break;
        }
    }
    // Append remaining enabled & non-auth-paused providers in list order
    for (NSDictionary *p in all) {
        if (![p[@"enabled"] boolValue] || [p[@"authPaused"] boolValue]) continue;
        if ([ZUSAIRStringVal(p[@"id"]) isEqualToString:activeId]) continue;
        [ordered addObject:p];
    }
    return ordered;
}

static void ZUSAIRRequestWithFailover(NSArray<NSDictionary *> *providers,
                                      NSUInteger index,
                                      NSArray<NSDictionary *> *messages,
                                      void (^completion)(NSString * _Nullable replyText)) {
    if (index >= providers.count) {
        if (completion) completion(nil);
        return;
    }

    NSDictionary *provider = providers[index];
    NSString *pid = ZUSAIRStringVal(provider[@"id"]);

    ZUSAIRRequestSingleProvider(provider, messages, ^(NSString *replyText, NSInteger httpStatus, NSString *errorMsg, __unused NSTimeInterval elapsedSec) {
        if (replyText.length) {
            ZUSAIRUpdateProviderStatus(pid, @NO, @"");
            if (completion) completion(replyText);
            return;
        }

        if (httpStatus == 401 || httpStatus == 403) {
            NSString *pausedErr = [NSString stringWithFormat:@"%@ (%@)",
                                   @"Tạm dừng do lỗi xác thực",
                                   errorMsg ?: @"401/403"];
            ZUSAIRUpdateProviderStatus(pid, @YES, pausedErr);
            ZUSModLog(@"AI: nhà cung cấp %@ bị tạm dừng do lỗi xác thực: %@", provider[@"name"], errorMsg);
        } else {
            ZUSAIRUpdateProviderStatus(pid, nil, errorMsg ?: @"Request failed");
            ZUSModLog(@"AI: nhà cung cấp %@ lỗi (%@), chuyển sang dự phòng...", provider[@"name"], errorMsg);
        }

        ZUSAIRRequestWithFailover(providers, index + 1, messages, completion);
    });
}

#pragma mark - Zalo Native Bridges (Contacts, Context, Silent Background Send)

static NSString *ZUSAIRSenderDisplayName(id chat, NSString *groupId) {
    NSString *fuid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "fuid"));
    if (groupId.length && fuid.length) {
        Class groupMgrCls = NSClassFromString(@"GroupFlowManager");
        id groupMgr = ZUSAIRIdSel(groupMgrCls, "sharedGroupFlowManager");
        SEL sel = sel_registerName("getDisplayNameOfMemberId:inGroupId:haveInfo:");
        if (groupMgr && [groupMgr respondsToSelector:sel]) {
            NSString *name = ZUSAIRStringVal(((id (*)(id, SEL, id, id, id))objc_msgSend)(groupMgr, sel, fuid, groupId, nil));
            if (name.length) return name;
        }
    }
    NSString *dn = ZUSAIRStringVal(ZUSAIRIdSel(chat, "displayname"));
    return dn.length ? dn : (fuid ?: @"User");
}

static BOOL ZUSAIRIsPlainTextChatEntity(id chat) {
    if (!chat) return NO;
    if (ZUSAIRUIntSel(chat, "mediatype") != 0) return NO;
    if (ZUSAIRBoolSel(chat, "isMessageUndoOrDelete") ||
        ZUSAIRBoolSel(chat, "isPhotoType") ||
        ZUSAIRBoolSel(chat, "isVideoType") ||
        ZUSAIRBoolSel(chat, "isVoiceType") ||
        ZUSAIRBoolSel(chat, "isFileType") ||
        ZUSAIRBoolSel(chat, "isStickerMessage") ||
        ZUSAIRBoolSel(chat, "isGifPhotoType") ||
        ZUSAIRBoolSel(chat, "isDoodleType") ||
        ZUSAIRBoolSel(chat, "isMessageCall") ||
        ZUSAIRBoolSel(chat, "isMessageMultimedia")) {
        return NO;
    }
    NSString *msg = ZUSAIRStringVal(ZUSAIRIdSel(chat, "message"));
    return [msg stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].length > 0;
}

static void ZUSAIRLoadContextMessages(NSString *threadId,
                                      BOOL isGroup,
                                      NSString *mergedUserText,
                                      void (^completion)(NSArray<NSDictionary *> *messages)) {
    BOOL ctxEnabled = [ZUSAIRGetConfigValue(@"contextEnabled") boolValue];
    NSInteger ctxCount = [ZUSAIRGetConfigValue(@"contextCount") integerValue];
    NSInteger ctxMinutes = [ZUSAIRGetConfigValue(@"contextWindowMinutes") integerValue];

    if (!ctxEnabled || ctxCount <= 0) {
        NSArray *fallback = mergedUserText.length ? @[ @{ @"role": @"user", @"content": mergedUserText } ] : @[];
        if (completion) completion(fallback);
        return;
    }

    id convModel = nil;
    Class dataFlowCls = NSClassFromString(@"ChatDataFlow");
    id dataFlow = ZUSAIRIdSel(dataFlowCls, "sharedChatDataFlow");
    SEL getConvSel = sel_registerName("getConversationModelByThreadId:withType:");
    NSUInteger convType = isGroup ? 1 : 0;

    if (dataFlow && [dataFlow respondsToSelector:getConvSel]) {
        convModel = ((id (*)(id, SEL, id, NSUInteger))objc_msgSend)(dataFlow, getConvSel, threadId, convType);
    }
    if (!convModel) {
        Class chatMgrCls = NSClassFromString(@"ChatDataManager");
        id chatMgr = ZUSAIRIdSel(chatMgrCls, "sharedChatDataManager");
        if (chatMgr && [chatMgr respondsToSelector:getConvSel]) {
            convModel = ((id (*)(id, SEL, id, NSUInteger))objc_msgSend)(chatMgr, getConvSel, threadId, convType);
        }
    }

    if (!convModel) {
        NSArray *fallback = mergedUserText.length ? @[ @{ @"role": @"user", @"content": mergedUserText } ] : @[];
        if (completion) completion(fallback);
        return;
    }

    dispatch_group_t group = dispatch_group_create();
    NSMutableArray *collected = [NSMutableArray array];
    __block os_unfair_lock collectLock = OS_UNFAIR_LOCK_INIT;

    // 1. Load newest from ZDB via ChatDatabasePlugin
    id dbPlugin = ZUSAIRIdSel(convModel, "databasePlugin");
    SEL dbLoadSel = sel_registerName("loadNewestMessagesWithNumbLoad:failure:success:");
    if (dbPlugin && [dbPlugin respondsToSelector:dbLoadSel]) {
        NSInteger fetchN = MIN(MAX(ctxCount * 3, 12), 60);
        dispatch_group_enter(group);
        __block BOOL dbDone = NO;
        void (^finishDB)(NSArray *) = ^(NSArray *chats) {
            os_unfair_lock_lock(&collectLock);
            if (!dbDone) {
                dbDone = YES;
                if ([chats isKindOfClass:[NSArray class]]) {
                    [collected addObjectsFromArray:chats];
                }
                os_unfair_lock_unlock(&collectLock);
                dispatch_group_leave(group);
            } else {
                os_unfair_lock_unlock(&collectLock);
            }
        };
        ((void (*)(id, SEL, NSInteger, void (^)(id), void (^)(id)))objc_msgSend)(
            dbPlugin, dbLoadSel, fetchN,
            ^(__unused id err) { finishDB(nil); },
            ^(id res) { finishDB([res isKindOfClass:[NSArray class]] ? res : nil); }
        );
    }

    // 2. Also merge live in-memory messages via ConversationModel
    SEL memLoadSel = sel_registerName("getAllChatsInMemWithCompletion:");
    if ([convModel respondsToSelector:memLoadSel]) {
        dispatch_group_enter(group);
        __block BOOL memDone = NO;
        void (^finishMem)(NSArray *) = ^(NSArray *chats) {
            os_unfair_lock_lock(&collectLock);
            if (!memDone) {
                memDone = YES;
                if ([chats isKindOfClass:[NSArray class]]) {
                    [collected addObjectsFromArray:chats];
                }
                os_unfair_lock_unlock(&collectLock);
                dispatch_group_leave(group);
            } else {
                os_unfair_lock_unlock(&collectLock);
            }
        };
        ((void (*)(id, SEL, void (^)(id)))objc_msgSend)(
            convModel, memLoadSel,
            ^(id res) { finishMem([res isKindOfClass:[NSArray class]] ? res : nil); }
        );
    }

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        dispatch_group_wait(group, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)));

        NSArray *snapshot = nil;
        os_unfair_lock_lock(&collectLock);
        snapshot = [collected copy];
        os_unfair_lock_unlock(&collectLock);

        // Deduplicate by messageId and filter valid plain text strictly belonging to current threadId
        double nowSec = [[NSDate date] timeIntervalSince1970];
        NSMutableDictionary<NSString *, id> *unique = [NSMutableDictionary dictionary];
        for (id chat in snapshot) {
            if (!ZUSAIRIsPlainTextChatEntity(chat)) continue;

            // Hard isolation guard: never allow any message from another conversation or mismatched chat type
            BOOL chatIsGroup = ZUSAIRBoolSel(chat, "isGroup") || ZUSAIRBoolSel(chat, "getIsGroup") || (ZUSAIRUIntSel(chat, "_messagetype") == 1);
            if (chatIsGroup != isGroup) continue;
            NSString *chatTid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "getThreadId"));
            if (chatTid.length) {
                if (![chatTid isEqualToString:threadId]) continue;
            } else {
                NSString *cfuid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "fuid"));
                NSString *ctuid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "tuid"));
                if (![cfuid isEqualToString:threadId] && ![ctuid isEqualToString:threadId]) continue;
            }

            NSString *mid = ZUSAIRMessageIdString(chat);
            if (!mid.length) continue;
            if (ctxMinutes > 0) {
                double ts = ZUSAIRNormalizeTimestamp(ZUSAIRDoubleSel(chat, "ts"));
                if (ts > 0 && (nowSec - ts) > (double)ctxMinutes * 60.0) continue;
            }
            unique[mid] = chat;
        }

        NSArray *sorted = [unique.allValues sortedArrayUsingComparator:^NSComparisonResult(id a, id b) {
            double ta = ZUSAIRNormalizeTimestamp(ZUSAIRDoubleSel(a, "ts"));
            double tb = ZUSAIRNormalizeTimestamp(ZUSAIRDoubleSel(b, "ts"));
            if (ta < tb) return NSOrderedAscending;
            if (ta > tb) return NSOrderedDescending;
            return NSOrderedSame;
        }];

        NSInteger startIdx = MAX(0, (NSInteger)sorted.count - ctxCount);
        NSMutableArray<NSDictionary *> *apiMessages = [NSMutableArray array];
        for (NSInteger i = startIdx; i < (NSInteger)sorted.count; i++) {
            id chat = sorted[i];
            BOOL mine = ZUSAIRBoolSel(chat, "isFromOwner");
            NSString *text = [ZUSAIRStringVal(ZUSAIRIdSel(chat, "message")) stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (!text.length) continue;

            NSString *content = text;
            if (isGroup && !mine) {
                content = [NSString stringWithFormat:@"[%@]: %@", ZUSAIRSenderDisplayName(chat, threadId), text];
            }
            [apiMessages addObject:@{
                @"role": mine ? @"assistant" : @"user",
                @"content": content,
            }];
        }

        // Ensure latest incoming merged user text is present at the tail
        NSDictionary *last = apiMessages.lastObject;
        if (mergedUserText.length &&
            (!last || ![last[@"role"] isEqualToString:@"user"] || ![last[@"content"] containsString:mergedUserText])) {
            [apiMessages addObject:@{
                @"role": @"user",
                @"content": mergedUserText,
            }];
        }

        if (completion) completion([apiMessages copy]);
    });
}

static void ZUSAIRMarkMessageIdProcessed(NSString *msgId) {
    if (!msgId.length) return;
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    [ZUSAIRProcessedMsgIds addObject:msgId];
    while (ZUSAIRProcessedMsgIds.count > ZUSAIRMaxDedupIds) {
        [ZUSAIRProcessedMsgIds removeObjectAtIndex:0];
    }
    os_unfair_lock_unlock(&ZUSAIRStateLock);
}

static BOOL ZUSAIRCheckAndMarkMessageId(NSString *msgId) {
    if (!msgId.length) return NO;
    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    BOOL already = [ZUSAIRProcessedMsgIds containsObject:msgId];
    if (!already) {
        [ZUSAIRProcessedMsgIds addObject:msgId];
        while (ZUSAIRProcessedMsgIds.count > ZUSAIRMaxDedupIds) {
            [ZUSAIRProcessedMsgIds removeObjectAtIndex:0];
        }
    }
    os_unfair_lock_unlock(&ZUSAIRStateLock);
    return !already;
}

static void ZUSAIRSendSilentReplyOnMainThread(NSString *replyText, NSString *threadId, BOOL isGroup) {
    if (!replyText.length || !threadId.length) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        Class sendHelperCls = NSClassFromString(@"ChatSendHelper");
        SEL createTextsSel = sel_registerName("createTextChatEntitiesWithText:andMentionInfo:threadId:isSendToGroup:");
        SEL sendManySel = sel_registerName("sendLocalMessages:");
        SEL sendOneSel = sel_registerName("sendLocalMessage:needUpload:");

        if (sendHelperCls &&
            [sendHelperCls respondsToSelector:createTextsSel] &&
            [sendHelperCls respondsToSelector:sendManySel]) {
            id entitiesObj = ((id (*)(id, SEL, id, id, id, BOOL))objc_msgSend)(
                sendHelperCls, createTextsSel, replyText, nil, threadId, isGroup
            );
            if ([entitiesObj isKindOfClass:[NSArray class]] && ((NSArray *)entitiesObj).count > 0) {
                for (id e in (NSArray *)entitiesObj) {
                    ZUSAIRMarkMessageIdProcessed(ZUSAIRMessageIdString(e));
                }
                ((void (*)(id, SEL, id))objc_msgSend)(sendHelperCls, sendManySel, entitiesObj);
                ZUSAIRRecordStatus([NSString stringWithFormat:@"Đã trả lời %@ (%lu ký tự)", threadId, (unsigned long)replyText.length]);
                return;
            }
        }

        // Fallback via ChatDataManager +createLocalChatChatWithMessage:...
        Class chatMgrCls = NSClassFromString(@"ChatDataManager");
        SEL createOneSel = sel_registerName("createLocalChatChatWithMessage:withMediaType:withClientIdIfNeed:toUserId:isGroupChat:referenceSrc:");
        if (chatMgrCls && sendHelperCls &&
            [chatMgrCls respondsToSelector:createOneSel] &&
            [sendHelperCls respondsToSelector:sendOneSel]) {
            id entity = ((id (*)(id, SEL, id, int, id, id, BOOL, NSInteger))objc_msgSend)(
                chatMgrCls, createOneSel, replyText, 0, nil, threadId, isGroup, 0
            );
            if (entity) {
                ZUSAIRMarkMessageIdProcessed(ZUSAIRMessageIdString(entity));
                ((void (*)(id, SEL, id, BOOL))objc_msgSend)(sendHelperCls, sendOneSel, entity, NO);
                ZUSAIRRecordStatus([NSString stringWithFormat:@"Đã trả lời (dự phòng) %@ (%lu ký tự)", threadId, (unsigned long)replyText.length]);
            } else {
                ZUSAIRRecordStatus([NSString stringWithFormat:@"Gửi thất bại: tạo đối tượng tin nhắn trống (%@)", threadId]);
            }
        } else {
            ZUSAIRRecordStatus(@"Gửi thất bại: không tìm thấy phương thức ChatSendHelper");
        }
    });
}

#pragma mark - 5-Layer Anti-False-Trigger Gate & Debounced Pipeline

static BOOL ZUSAIRIsThreadAllowed(NSString *threadId, BOOL isGroup, BOOL isMentionMe) {
    if (!threadId.length) return NO;

    if (isGroup) {
        if (![ZUSAIRGetConfigValue(@"groupChatEnabled") boolValue]) return NO;
        BOOL onlyMention = [ZUSAIRGetConfigValue(@"groupOnlyWhenMentioned") boolValue];
        if (onlyMention && !isMentionMe) return NO;
        return YES;
    }

    if (![ZUSAIRGetConfigValue(@"singleChatEnabled") boolValue]) return NO;

    // Safe default: Whitelist mode (friendMode == 0), empty whitelist replies to NOBODY
    NSArray<NSString *> *whitelist = ZUSAIRGetConfigValue(@"whitelistFriends");
    if (![whitelist isKindOfClass:[NSArray class]] || whitelist.count == 0) {
        return NO;
    }
    return [whitelist containsObject:threadId];
}

static void ZUSAIRDispatchPendingThread(NSString *threadId) {
    NSString *mergedText = nil;
    BOOL isGroup = NO;

    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    [ZUSAIRPendingTimers removeObjectForKey:threadId];

    if ([ZUSAIRInFlightThreads containsObject:threadId]) {
        os_unfair_lock_unlock(&ZUSAIRStateLock);
        return;
    }

    NSMutableArray<NSString *> *texts = ZUSAIRPendingTexts[threadId];
    if (texts.count > 0) {
        mergedText = [texts componentsJoinedByString:@"\n"];
        [ZUSAIRPendingTexts removeObjectForKey:threadId];
    }
    isGroup = [ZUSAIRPendingGroupFlags[threadId] boolValue];
    [ZUSAIRPendingGroupFlags removeObjectForKey:threadId];

    if (!mergedText.length) {
        os_unfair_lock_unlock(&ZUSAIRStateLock);
        return;
    }
    [ZUSAIRInFlightThreads addObject:threadId];
    os_unfair_lock_unlock(&ZUSAIRStateLock);

    NSArray<NSDictionary *> *providers = ZUSAIROrderedFailoverProviders();
    if (providers.count == 0) {
        os_unfair_lock_lock(&ZUSAIRStateLock);
        [ZUSAIRInFlightThreads removeObject:threadId];
        os_unfair_lock_unlock(&ZUSAIRStateLock);
        return;
    }

    ZUSAIRLoadContextMessages(threadId, isGroup, mergedText, ^(NSArray<NSDictionary *> *messages) {
        if (!messages.count) {
            os_unfair_lock_lock(&ZUSAIRStateLock);
            [ZUSAIRInFlightThreads removeObject:threadId];
            os_unfair_lock_unlock(&ZUSAIRStateLock);
            return;
        }

        NSString *sysPrompt = [ZUSAIRStringVal(ZUSAIRGetConfigValue(@"systemPrompt")) stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (!sysPrompt.length) {
            sysPrompt = ZUSAIRDefaultSystemPrompt();
        }
        NSMutableArray<NSDictionary *> *requestMessages = [NSMutableArray arrayWithCapacity:messages.count + 1];
        [requestMessages addObject:@{ @"role": @"system", @"content": sysPrompt }];
        [requestMessages addObjectsFromArray:messages];

        ZUSAIRRequestWithFailover(providers, 0, requestMessages, ^(NSString *replyText) {
            if (replyText.length) {
                ZUSAIRSendSilentReplyOnMainThread(replyText, threadId, isGroup);
            } else {
                ZUSAIRRecordStatus([NSString stringWithFormat:@"Yêu cầu thất bại: không có phản hồi khả dụng (%@)", threadId]);
            }
            os_unfair_lock_lock(&ZUSAIRStateLock);
            [ZUSAIRInFlightThreads removeObject:threadId];
            os_unfair_lock_unlock(&ZUSAIRStateLock);
        });
    });
}

static void ZUSAIRHandleIncomingChatEntity(id chat) {
    if (!chat || !ZUSAIRIsEnabled()) return;

    // Layer 1: Cold-start / pullOffline (first 15s only) / offline-sync / 60s age
    NSTimeInterval uptime = CACurrentMediaTime() - ZUSAIRBootTimestamp;
    if (uptime < ZUSAIRBootGraceSeconds) return;

    if (uptime < 15.0) {
        Class chatMgrCls = NSClassFromString(@"ChatDataManager");
        id chatMgr = ZUSAIRIdSel(chatMgrCls, "sharedChatDataManager");
        if (chatMgr && [chatMgr respondsToSelector:sel_registerName("isPullOfflineReady")]) {
            if (!ZUSAIRBoolSel(chatMgr, "isPullOfflineReady")) return;
        }
    }

    if (ZUSAIRBoolSel(chat, "_isOffline") || ZUSAIRBoolSel(chat, "isOffline") || ZUSAIRBoolSel(chat, "_isColdStart")) {
        return;
    }

    double msgTs = ZUSAIRNormalizeTimestamp(ZUSAIRDoubleSel(chat, "ts"));
    double nowSec = [[NSDate date] timeIntervalSince1970];
    if (msgTs > 0 && fabs(nowSec - msgTs) > ZUSAIRMaxMessageAgeSeconds) {
        return;
    }

    // Layer 2: Filter self-sent / OA / recalled
    if (ZUSAIRBoolSel(chat, "isFromOwner") || ZUSAIRBoolSel(chat, "isFromOA") || ZUSAIRBoolSel(chat, "isMessageUndoOrDelete")) {
        return;
    }
    NSString *fuid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "fuid"));
    NSString *myUid = ZUSAIRStringVal(ZUSAIRIdSel(chat, "userid"));
    if (fuid.length && myUid.length && [fuid isEqualToString:myUid]) {
        return;
    }

    // Layer 3: Plain text only
    if (!ZUSAIRIsPlainTextChatEntity(chat)) return;

    // Layer 4: Thread & scope & whitelist check
    BOOL isGroup = ZUSAIRBoolSel(chat, "isGroup") || ZUSAIRBoolSel(chat, "getIsGroup") || (ZUSAIRUIntSel(chat, "_messagetype") == 1);
    NSString *threadId = ZUSAIRStringVal(ZUSAIRIdSel(chat, "getThreadId"));
    if (!threadId.length) {
        threadId = isGroup ? ZUSAIRStringVal(ZUSAIRIdSel(chat, "tuid")) : fuid;
    }
    BOOL isMentionMe = ZUSAIRBoolSel(chat, "isMentionMe");
    if (!ZUSAIRIsThreadAllowed(threadId, isGroup, isMentionMe)) {
        if (!isGroup && threadId.length) {
            ZUSAIRRecordStatus([NSString stringWithFormat:@"Không kích hoạt: chat đơn %@ không nằm trong danh sách trắng", threadId]);
        }
        return;
    }

    // Layer 5: messageId dedup (ChatEntity.messageId is a MessageId object, extract composeKey / globalIdStr / clientIdStr)
    NSString *msgId = ZUSAIRMessageIdString(chat);
    if (!ZUSAIRCheckAndMarkMessageId(msgId)) return;

    NSString *text = [ZUSAIRStringVal(ZUSAIRIdSel(chat, "message")) stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!text.length) return;
    if (isGroup) {
        text = [NSString stringWithFormat:@"[%@]: %@", ZUSAIRSenderDisplayName(chat, threadId), text];
    }

    ZUSAIRRecordStatus([NSString stringWithFormat:@"Nhận tin mới từ %@, chuẩn bị gọi AI...", threadId]);

    NSTimeInterval delay = [ZUSAIRGetConfigValue(@"debounceSeconds") doubleValue];
    if (delay < 0.5) delay = 0.5;

    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    dispatch_block_t prev = ZUSAIRPendingTimers[threadId];
    if (prev) dispatch_block_cancel(prev);

    NSMutableArray<NSString *> *buf = ZUSAIRPendingTexts[threadId];
    if (!buf) {
        buf = [NSMutableArray array];
        ZUSAIRPendingTexts[threadId] = buf;
    }
    [buf addObject:text];
    ZUSAIRPendingGroupFlags[threadId] = @(isGroup);

    NSString *tidCopy = [threadId copy];
    dispatch_block_t block = dispatch_block_create(0, ^{
        ZUSAIRDispatchPendingThread(tidCopy);
    });
    ZUSAIRPendingTimers[threadId] = block;
    os_unfair_lock_unlock(&ZUSAIRStateLock);

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)),
                   dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0),
                   block);
}

#pragma mark - Hook Implementation

static void ZUSAIRHookInsertIncomingMsg(id self, SEL _cmd, id messages, id completion) {
    if (ZUSAIROrigInsertIncomingMsg) {
        ZUSAIROrigInsertIncomingMsg(self, _cmd, messages, completion);
    }

    if (!messages || !ZUSAIRIsEnabled()) return;

    if ([messages isKindOfClass:[NSArray class]]) {
        for (id chat in (NSArray *)messages) {
            ZUSAIRHandleIncomingChatEntity(chat);
        }
    } else {
        ZUSAIRHandleIncomingChatEntity(messages);
    }
}

static void ZUSAIRHookAddChat(id self, SEL _cmd, id chat, id userId, BOOL willAlert, NSInteger fromSrc, id successBlock, id failureBlock) {
    if (ZUSAIROrigAddChat) {
        ZUSAIROrigAddChat(self, _cmd, chat, userId, willAlert, fromSrc, successBlock, failureBlock);
    }
    if (chat && ZUSAIRIsEnabled()) {
        ZUSAIRHandleIncomingChatEntity(chat);
    }
}

static void ZUSAIRHookAddChats(id self, SEL _cmd, id chats, id userId, BOOL willAlert, NSInteger fromSrc, id successBlock, id failureBlock) {
    if (ZUSAIROrigAddChats) {
        ZUSAIROrigAddChats(self, _cmd, chats, userId, willAlert, fromSrc, successBlock, failureBlock);
    }
    if (!chats || !ZUSAIRIsEnabled()) return;
    if ([chats isKindOfClass:[NSArray class]]) {
        for (id chat in (NSArray *)chats) {
            ZUSAIRHandleIncomingChatEntity(chat);
        }
    } else {
        ZUSAIRHandleIncomingChatEntity(chats);
    }
}

#pragma mark - Friend Contact Fetcher (FriendFlowManager + InboxDataManager)

@interface ZUSAIRContactEntry : NSObject
@property (nonatomic, copy) NSString *uid;
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *subtitle;
@end

@implementation ZUSAIRContactEntry
@end

static NSArray<ZUSAIRContactEntry *> *ZUSAIRLoadAllFriendsAndRecentUsers(void) {
    NSMutableDictionary<NSString *, ZUSAIRContactEntry *> *byUid = [NSMutableDictionary dictionary];
    NSString *myUid = nil;

    // 1. Primary: FriendFlowManager (merge sorted non-blocked array + non-blocked dictionary so it works even before opening Contacts tab)
    Class friendMgrCls = NSClassFromString(@"FriendFlowManager");
    id friendMgr = ZUSAIRIdSel(friendMgrCls, "sharedFriendFlowManager");
    NSMutableArray *buddies = [NSMutableArray array];
    if (friendMgr) {
        id sorted = ZUSAIRIdSel(friendMgr, "nonBlockedFriendSortedArray");
        if ([sorted isKindOfClass:[NSArray class]] && ((NSArray *)sorted).count > 0) {
            [buddies addObjectsFromArray:(NSArray *)sorted];
        }
        id nonBlockedDict = ZUSAIRIdSel(friendMgr, "copyNonBlockedFriendsDictionary");
        if ([nonBlockedDict isKindOfClass:[NSDictionary class]] && ((NSDictionary *)nonBlockedDict).count > 0) {
            [buddies addObjectsFromArray:[(NSDictionary *)nonBlockedDict allValues]];
        }
        if (buddies.count == 0) {
            id fallbackArr = ZUSAIRIdSel(friendMgr, "copySortedNonBlockedFriendsArray");
            if (![fallbackArr isKindOfClass:[NSArray class]] || ((NSArray *)fallbackArr).count == 0) {
                fallbackArr = ZUSAIRIdSel(friendMgr, "copySortedFriendsArray");
            }
            if ([fallbackArr isKindOfClass:[NSArray class]] && ((NSArray *)fallbackArr).count > 0) {
                [buddies addObjectsFromArray:(NSArray *)fallbackArr];
            }
        }
        if (buddies.count == 0) {
            id allDict = ZUSAIRIdSel(friendMgr, "copyZaloContactDictionary");
            if ([allDict isKindOfClass:[NSDictionary class]] && ((NSDictionary *)allDict).count > 0) {
                [buddies addObjectsFromArray:[(NSDictionary *)allDict allValues]];
            }
        }
    }

    for (id buddy in buddies) {
        // In Zalo BuddyEntity: `userid` is the logged-in owner's UID, while `zaloid` is the friend's UID!
        NSString *ownerUid = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "userid"));
        if (!myUid.length && ownerUid.length && ![ownerUid isEqualToString:@"0"]) {
            myUid = ownerUid;
        }
        if (ZUSAIRBoolSel(buddy, "isDeactivated")) continue;

        NSString *uid = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "zaloid"));
        if (!uid.length) {
            uid = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "getContactID"));
        }
        if (!uid.length || [uid isEqualToString:@"0"] || byUid[uid]) continue;
        if (ownerUid.length && [uid isEqualToString:ownerUid]) continue;

        NSString *contactName = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "contactname"));
        NSString *contactTitle = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "getContactTitle"));
        NSString *displayName = ZUSAIRStringVal(ZUSAIRIdSel(buddy, "displayname"));
        NSString *title = contactName.length ? contactName : (contactTitle.length ? contactTitle : (displayName.length ? displayName : uid));

        ZUSAIRContactEntry *entry = [ZUSAIRContactEntry new];
        entry.uid = uid;
        entry.name = title;
        if (displayName.length && ![title isEqualToString:displayName]) {
            entry.subtitle = [NSString stringWithFormat:@"%@ · %@", displayName, uid];
        } else {
            entry.subtitle = uid;
        }
        byUid[uid] = entry;
    }

    // 2. Supplement: InboxDataManager recent 1-on-1 conversations (inboxList is InboxEntityList, not NSArray)
    Class inboxMgrCls = NSClassFromString(@"InboxDataManager");
    id inboxMgr = ZUSAIRIdSel(inboxMgrCls, "sharedInboxDataManager");
    id inboxList = inboxMgr ? ZUSAIRIdSel(inboxMgr, "inboxList") : nil;
    NSArray *inboxItems = nil;
    if ([inboxList isKindOfClass:[NSArray class]]) {
        inboxItems = (NSArray *)inboxList;
    } else if (inboxList) {
        id singleDict = ZUSAIRIdSel(inboxList, "shallowCloneSingleDict");
        if ([singleDict isKindOfClass:[NSDictionary class]] && ((NSDictionary *)singleDict).count > 0) {
            inboxItems = [(NSDictionary *)singleDict allValues];
        } else {
            id cloned = ZUSAIRIdSel(inboxList, "shallowClone");
            if ([cloned isKindOfClass:[NSArray class]]) {
                inboxItems = (NSArray *)cloned;
            }
        }
    }

    if ([inboxItems isKindOfClass:[NSArray class]]) {
        for (id inbox in inboxItems) {
            if (ZUSAIRBoolSel(inbox, "isGroupMessage") ||
                ZUSAIRBoolSel(inbox, "isRoomMessage") ||
                ZUSAIRBoolSel(inbox, "isInvitationBox") ||
                ZUSAIRBoolSel(inbox, "isDefaultMessage")) {
                continue;
            }
            NSString *ownerUid = ZUSAIRStringVal(ZUSAIRIdSel(inbox, "userid"));
            if (!myUid.length && ownerUid.length && ![ownerUid isEqualToString:@"0"]) {
                myUid = ownerUid;
            }
            NSString *uid = ZUSAIRStringVal(ZUSAIRIdSel(inbox, "threadid"));
            if (!uid.length || [uid isEqualToString:@"0"] || byUid[uid]) continue;
            if ((myUid.length && [uid isEqualToString:myUid]) ||
                (ownerUid.length && [uid isEqualToString:ownerUid])) {
                continue;
            }

            NSString *dn = ZUSAIRStringVal(ZUSAIRIdSel(inbox, "_displayname")) ?: ZUSAIRStringVal(ZUSAIRSafeKVC(inbox, @"_displayname"));
            if (!dn.length && friendMgr) {
                SEL dnSel = sel_registerName("displayNameForUserID:");
                if ([friendMgr respondsToSelector:dnSel]) {
                    dn = ZUSAIRStringVal(((id (*)(id, SEL, id))objc_msgSend)(friendMgr, dnSel, uid));
                }
            }
            ZUSAIRContactEntry *entry = [ZUSAIRContactEntry new];
            entry.uid = uid;
            entry.name = dn.length ? dn : uid;
            entry.subtitle = [NSString stringWithFormat:@"%@ · %@", @"Gần đây", uid];
            byUid[uid] = entry;
        }
    }

    NSArray<NSString *> *wl = ZUSAIRGetConfigValue(@"whitelistFriends");
    NSSet<NSString *> *wlSet = [NSSet setWithArray:([wl isKindOfClass:[NSArray class]] ? wl : @[])];
    // Include any manually saved UID even if not in current list
    for (NSString *uid in wlSet) {
        if (uid.length && !byUid[uid]) {
            ZUSAIRContactEntry *entry = [ZUSAIRContactEntry new];
            entry.uid = uid;
            entry.name = uid;
            entry.subtitle = @"Trong danh sách trắng";
            byUid[uid] = entry;
        }
    }

    return [byUid.allValues sortedArrayUsingComparator:^NSComparisonResult(ZUSAIRContactEntry *a, ZUSAIRContactEntry *b) {
        BOOL aSel = [wlSet containsObject:a.uid];
        BOOL bSel = [wlSet containsObject:b.uid];
        if (aSel != bSel) return aSel ? NSOrderedAscending : NSOrderedDescending;
        return [a.name localizedCaseInsensitiveCompare:b.name];
    }];
}

#pragma mark - UI: Provider Editor (API Key Never Prefilled)

@interface ZUSAIRProviderEditVC : UITableViewController
@property (nonatomic, copy, nullable) NSDictionary *editingProvider;
@property (nonatomic, copy) void (^onSaved)(void);
@end

@implementation ZUSAIRProviderEditVC {
    UITextField *_nameField;
    UITextField *_urlField;
    UITextField *_keyField;
    UITextField *_modelField;
    UISwitch *_enabledSwitch;
    BOOL _hasExistingKey;
}

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.editingProvider
        ? @"Sửa nhà cung cấp"
        : @"Thêm nhà cung cấp";

    NSString *pid = ZUSAIRStringVal(self.editingProvider[@"id"]);
    _hasExistingKey = pid.length ? ZUSAIRKeychainHasKey(pid) : NO;

    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Hủy"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(didCancel)];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Lưu"
                                         style:UIBarButtonItemStyleDone
                                        target:self
                                        action:@selector(didSave)];

    _nameField = [self makeField:@"VD: OpenAI / DeepSeek"
                            text:ZUSAIRStringVal(self.editingProvider[@"name"])
                          secure:NO];
    _urlField = [self makeField:@"https://api.openai.com/v1"
                           text:ZUSAIRStringVal(self.editingProvider[@"baseURL"])
                         secure:NO];
    _urlField.keyboardType = UIKeyboardTypeURL;

    // Security rule: NEVER prefill stored API key into text field!
    NSString *keyPlaceholder = _hasExistingKey
        ? @"Đã lưu khóa (để trống để giữ nguyên)"
        : @"Nhập API Key (sk-...)";
    _keyField = [self makeField:keyPlaceholder text:@"" secure:YES];

    _modelField = [self makeField:@"VD: gpt-4o-mini"
                             text:ZUSAIRStringVal(self.editingProvider[@"model"])
                           secure:NO];

    _enabledSwitch = [UISwitch new];
    _enabledSwitch.on = self.editingProvider ? [self.editingProvider[@"enabled"] boolValue] : YES;
}

- (UITextField *)makeField:(NSString *)placeholder text:(NSString *)text secure:(BOOL)secure {
    UITextField *tf = [UITextField new];
    tf.placeholder = placeholder;
    tf.text = text ?: @"";
    tf.secureTextEntry = secure;
    tf.autocorrectionType = UITextAutocorrectionTypeNo;
    tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
    tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    tf.font = [UIFont systemFontOfSize:15.0];
    tf.translatesAutoresizingMaskIntoConstraints = NO;
    return tf;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.editingProvider ? 2 : 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (section == 0) ? 5 : 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) {
        return @"URL tự động hỗ trợ có hoặc không có /v1/chat/completions; API Key lưu an toàn trong Keychain và không bao giờ hiển thị lại.";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    if (indexPath.section == 1) {
        cell.textLabel.text = @"Xóa nhà cung cấp này";
        cell.textLabel.textColor = [UIColor systemRedColor];
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        return cell;
    }

    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.row == 4) {
        cell.textLabel.text = @"Bật nhà cung cấp (dùng khi chuyển dự phòng)";
        cell.accessoryView = _enabledSwitch;
        return cell;
    }

    NSArray<NSString *> *labels = @[
        @"Tên",
        @"URL API",
        @"API Key",
        @"Mô hình",
    ];
    NSArray<UITextField *> *fields = @[ _nameField, _urlField, _keyField, _modelField ];

    UILabel *lbl = [UILabel new];
    lbl.text = labels[indexPath.row];
    lbl.font = [UIFont systemFontOfSize:15.0 weight:UIFontWeightMedium];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    [cell.contentView addSubview:lbl];

    UITextField *tf = fields[indexPath.row];
    [cell.contentView addSubview:tf];

    [NSLayoutConstraint activateConstraints:@[
        [lbl.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16.0],
        [lbl.centerYAnchor constraintEqualToAnchor:cell.contentView.centerYAnchor],
        [lbl.widthAnchor constraintEqualToConstant:76.0],
        [tf.leadingAnchor constraintEqualToAnchor:lbl.trailingAnchor constant:8.0],
        [tf.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16.0],
        [tf.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10.0],
        [tf.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10.0],
    ]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 1 && self.editingProvider) {
        NSString *pid = ZUSAIRStringVal(self.editingProvider[@"id"]);
        ZUSAIRDeleteProvider(pid);
        if (self.onSaved) self.onSaved();
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

- (void)didCancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)didSave {
    NSString *name = [_nameField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *url = [_urlField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *key = [_keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *model = [_modelField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    if (!name.length || !url.length || !model.length || (!_hasExistingKey && !key.length)) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Thiếu thông tin"
                                                                       message:@"Vui lòng điền tên, URL, API Key và mô hình."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    NSString *pid = ZUSAIRStringVal(self.editingProvider[@"id"]);
    if (!pid.length) pid = [NSUUID UUID].UUIDString;

    NSDictionary *dict = @{
        @"id": pid,
        @"name": name,
        @"baseURL": url,
        @"model": model,
        @"enabled": @(_enabledSwitch.isOn),
        @"authPaused": self.editingProvider ? (self.editingProvider[@"authPaused"] ?: @NO) : @NO,
        @"lastError": self.editingProvider ? (self.editingProvider[@"lastError"] ?: @"") : @"",
    };

    ZUSAIRUpsertProvider(dict, key.length ? key : nil);
    if (self.onSaved) self.onSaved();
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

#pragma mark - UI: Searchable Friend Whitelist Picker

@interface ZUSAIRFriendWhitelistVC : UITableViewController <UISearchResultsUpdating>
@property (nonatomic, copy) void (^onChanged)(void);
@end

@implementation ZUSAIRFriendWhitelistVC {
    NSArray<ZUSAIRContactEntry *> *_allEntries;
    NSArray<ZUSAIRContactEntry *> *_filtered;
    NSMutableSet<NSString *> *_selectedUids;
    UISearchController *_searchController;
}

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSArray *saved = ZUSAIRGetConfigValue(@"whitelistFriends");
    _selectedUids = [NSMutableSet setWithArray:([saved isKindOfClass:[NSArray class]] ? saved : @[])];
    _allEntries = ZUSAIRLoadAllFriendsAndRecentUsers();
    _filtered = _allEntries;

    [self updateTitle];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Xóa hết"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(didTapClear)];

    _searchController = [[UISearchController alloc] initWithSearchResultsController:nil];
    _searchController.searchResultsUpdater = self;
    _searchController.obscuresBackgroundDuringPresentation = NO;
    _searchController.searchBar.placeholder = @"Tìm tên hoặc UID";
    self.navigationItem.searchController = _searchController;
    self.navigationItem.hidesSearchBarWhenScrolling = NO;
    self.definesPresentationContext = YES;
}

- (void)updateTitle {
    self.title = [NSString stringWithFormat:@"%@ (%lu)",
                  @"Danh sách trắng",
                  (unsigned long)_selectedUids.count];
}

- (void)saveSelection {
    ZUSAIRSetConfigValue(@"whitelistFriends", _selectedUids.allObjects);
    [self updateTitle];
    if (self.onChanged) self.onChanged();
}

- (void)didTapClear {
    [_selectedUids removeAllObjects];
    [self saveSelection];
    [self.tableView reloadData];
}

- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    NSString *kw = [searchController.searchBar.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!kw.length) {
        _filtered = _allEntries;
    } else {
        NSMutableArray<ZUSAIRContactEntry *> *hits = [NSMutableArray array];
        for (ZUSAIRContactEntry *e in _allEntries) {
            if ([e.name rangeOfString:kw options:NSCaseInsensitiveSearch].location != NSNotFound ||
                [e.uid rangeOfString:kw options:NSCaseInsensitiveSearch].location != NSNotFound ||
                [e.subtitle rangeOfString:kw options:NSCaseInsensitiveSearch].location != NSNotFound) {
                [hits addObject:e];
            }
        }
        _filtered = hits;
    }
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _filtered.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Nếu danh sách trắng trống, AI sẽ không tự trả lời bất kỳ bạn bè nào.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *rid = @"ZUSAIRFriendCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:rid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:rid];
    }
    ZUSAIRContactEntry *e = _filtered[indexPath.row];
    cell.textLabel.text = e.name;
    cell.detailTextLabel.text = e.subtitle;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    cell.accessoryType = [_selectedUids containsObject:e.uid] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    ZUSAIRContactEntry *e = _filtered[indexPath.row];
    if ([_selectedUids containsObject:e.uid]) {
        [_selectedUids removeObject:e.uid];
    } else {
        [_selectedUids addObject:e.uid];
    }
    [self saveSelection];
    [tableView reloadRowsAtIndexPaths:@[ indexPath ] withRowAnimation:UITableViewRowAnimationNone];
}

@end

#pragma mark - UI: System Prompt / Persona Editor

@interface ZUSAIRSystemPromptVC : UIViewController
@property (nonatomic, copy) void (^onSaved)(void);
@end

@implementation ZUSAIRSystemPromptVC {
    UITextView *_textView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Tính cách & Giới hạn";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Lưu"
                                         style:UIBarButtonItemStyleDone
                                        target:self
                                        action:@selector(didSave)];

    UILabel *hint = [UILabel new];
    hint.numberOfLines = 0;
    hint.font = [UIFont systemFontOfSize:13.0];
    hint.textColor = [UIColor secondaryLabelColor];
    hint.text = @"Prompt này chỉ áp dụng cho tự động trả lời. Mã nguồn đã cách ly nghiêm ngặt từng hội thoại, AI không thể đọc nội dung cuộc trò chuyện khác.";
    hint.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:hint];

    _textView = [UITextView new];
    _textView.font = [UIFont systemFontOfSize:15.0];
    _textView.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    _textView.textColor = [UIColor labelColor];
    _textView.layer.cornerRadius = 12.0;
    _textView.textContainerInset = UIEdgeInsetsMake(12.0, 10.0, 12.0, 10.0);
    NSString *cur = ZUSAIRStringVal(ZUSAIRGetConfigValue(@"systemPrompt"));
    _textView.text = cur.length ? cur : ZUSAIRDefaultSystemPrompt();
    _textView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_textView];

    UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [resetBtn setTitle:@"Khôi phục mặc định (A Hai)"
              forState:UIControlStateNormal];
    resetBtn.titleLabel.font = [UIFont systemFontOfSize:15.0 weight:UIFontWeightMedium];
    [resetBtn addTarget:self action:@selector(didReset) forControlEvents:UIControlEventTouchUpInside];
    resetBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:resetBtn];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [hint.topAnchor constraintEqualToAnchor:safe.topAnchor constant:14.0],
        [hint.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16.0],
        [hint.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16.0],

        [_textView.topAnchor constraintEqualToAnchor:hint.bottomAnchor constant:12.0],
        [_textView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16.0],
        [_textView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16.0],
        [_textView.heightAnchor constraintEqualToConstant:200.0],

        [resetBtn.topAnchor constraintEqualToAnchor:_textView.bottomAnchor constant:14.0],
        [resetBtn.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
    ]];
}

- (void)didReset {
    _textView.text = ZUSAIRDefaultSystemPrompt();
}

- (void)didSave {
    NSString *trimmed = [_textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    ZUSAIRSetConfigValue(@"systemPrompt", trimmed.length ? trimmed : ZUSAIRDefaultSystemPrompt());
    if (self.onSaved) self.onSaved();
    [self.navigationController popViewControllerAnimated:YES];
}

@end

#pragma mark - UI: Main AI Reply Settings View Controller

@interface ZUSAIRSettingsViewController : UITableViewController
@end

@implementation ZUSAIRSettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Trả lời tự động AI";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    if (self.navigationController.viewControllers.firstObject == self) {
        self.navigationItem.leftBarButtonItem =
            [[UIBarButtonItem alloc] initWithTitle:@"Đóng"
                                             style:UIBarButtonItemStylePlain
                                            target:self
                                            action:@selector(didClose)];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)didClose {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 1; // Master switch state (owned by the ZUS panel)
    if (section == 1) return ZUSAIRProvidersSnapshot().count + 2; // Providers + Add + Q&A Test
    if (section == 2) return 4; // Single chat switch, Whitelist picker, Group switch, Group @me switch
    return 3; // System prompt / Persona, Context enabled, Context count
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Điều khiển";
    if (section == 1) return @"Nhà cung cấp AI";
    if (section == 2) return @"Phạm vi trả lời";
    return @"Tính cách & Ngữ cảnh";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) {
        NSString *note = @"Công tắc chính của AI tự trả lời nằm trong bảng ZUS; khi tắt, module thoát sớm ngay để giữ Zalo mượt.";
        NSString *st = ZUSAIRGetLastStatus();
        if (st.length) {
            return [NSString stringWithFormat:@"%@ %@\n%@", @"Trạng thái gần đây:", st, note];
        }
        return note;
    }
    if (section == 1) {
        return @"Tự động chuyển sang nhà cung cấp tiếp theo khi lỗi; lỗi 401/403 sẽ tạm dừng cho đến khi cập nhật khóa hoặc kiểm tra thành công.";
    }
    if (section == 2) {
        return @"Mặc định danh sách trắng: khi trống sẽ không trả lời bất kỳ bạn bè nào.";
    }
    if (section == 3) {
        return @"Ngữ cảnh được cách ly nghiêm ngặt theo từng cuộc trò chuyện, không bao giờ đọc nội dung hội thoại khác.";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 1) {
        NSArray<NSDictionary *> *providers = ZUSAIRProvidersSnapshot();
        if (indexPath.row < (NSInteger)providers.count) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
            NSDictionary *p = providers[indexPath.row];
            NSString *pid = ZUSAIRStringVal(p[@"id"]);
            NSString *activeId = ZUSAIRStringVal(ZUSAIRGetConfigValue(@"activeProviderId"));
            BOOL isActive = [pid isEqualToString:activeId];
            BOOL enabled = [p[@"enabled"] boolValue];
            BOOL paused = [p[@"authPaused"] boolValue];
            NSString *lastErr = ZUSAIRStringVal(p[@"lastError"]);

            NSString *prefix = isActive ? @"✓ " : @"   ";
            cell.textLabel.text = [NSString stringWithFormat:@"%@%@ (%@)", prefix, ZUSAIRStringVal(p[@"name"]) ?: @"", ZUSAIRStringVal(p[@"model"]) ?: @""];
            cell.textLabel.font = isActive ? [UIFont systemFontOfSize:15.0 weight:UIFontWeightSemibold] : [UIFont systemFontOfSize:15.0];

            if (paused) {
                cell.detailTextLabel.text = [NSString stringWithFormat:@"⏸ %@", lastErr.length ? lastErr : @"Tạm dừng (401/403)"];
                cell.detailTextLabel.textColor = [UIColor systemOrangeColor];
            } else if (!enabled) {
                cell.detailTextLabel.text = @"Đã tắt";
                cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
            } else if (lastErr.length) {
                cell.detailTextLabel.text = [NSString stringWithFormat:@"⚠ %@", lastErr];
                cell.detailTextLabel.textColor = [UIColor systemRedColor];
            } else {
                cell.detailTextLabel.text = ZUSAIRStringVal(p[@"baseURL"]);
                cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
            }
            cell.accessoryType = UITableViewCellAccessoryDetailButton;
            return cell;
        }

        UITableViewCell *actionCell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        if (indexPath.row == (NSInteger)providers.count) {
            actionCell.textLabel.text = @"＋ Thêm nhà cung cấp";
            actionCell.textLabel.textColor = [UIColor systemBlueColor];
        } else {
            actionCell.textLabel.text = @"🧪 Kiểm tra hỏi đáp";
            actionCell.textLabel.textColor = [UIColor systemGreenColor];
        }
        return actionCell;
    }

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    if (indexPath.section == 0) {
        cell.textLabel.text = @"Bật tự động trả lời AI";
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        // Read-only mirror of the ZUS panel master switch (ZUSModFeatureAI):
        // the bridge exposes no setter, so this switch only displays state.
        UISwitch *sw = [UISwitch new];
        sw.on = ZUSModEnabled(ZUSModFeatureAI);
        sw.enabled = NO;
        cell.accessoryView = sw;
    } else if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Bật trả lời chat đơn";
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *sw = [UISwitch new];
            sw.on = [ZUSAIRGetConfigValue(@"singleChatEnabled") boolValue];
            [sw addTarget:self action:@selector(toggleSingleChat:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else if (indexPath.row == 1) {
            NSArray *wl = ZUSAIRGetConfigValue(@"whitelistFriends");
            NSUInteger count = [wl isKindOfClass:[NSArray class]] ? wl.count : 0;
            cell.textLabel.text = @"Bạn bè danh sách trắng";
            cell.detailTextLabel.text = count > 0
                ? [NSString stringWithFormat:@"Đã chọn %lu", (unsigned long)count]
                : @"Trống (không trả lời)";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Bật trả lời nhóm";
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *sw = [UISwitch new];
            sw.on = [ZUSAIRGetConfigValue(@"groupChatEnabled") boolValue];
            [sw addTarget:self action:@selector(toggleGroupChat:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else {
            cell.textLabel.text = @"Chỉ trả lời nhóm khi @tôi";
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *sw = [UISwitch new];
            sw.on = [ZUSAIRGetConfigValue(@"groupOnlyWhenMentioned") boolValue];
            [sw addTarget:self action:@selector(toggleGroupMention:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        }
    } else if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            NSString *curPrompt = ZUSAIRStringVal(ZUSAIRGetConfigValue(@"systemPrompt"));
            BOOL isDefault = (!curPrompt.length || [curPrompt isEqualToString:ZUSAIRDefaultSystemPrompt()]);
            cell.textLabel.text = @"Tính cách & Giới hạn";
            cell.detailTextLabel.text = isDefault
                ? @"A Hai · Ngắn & dịu dàng"
                : @"Tùy chỉnh";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Bật ngữ cảnh hội thoại";
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *sw = [UISwitch new];
            sw.on = [ZUSAIRGetConfigValue(@"contextEnabled") boolValue];
            [sw addTarget:self action:@selector(toggleContext:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else {
            NSInteger cnt = [ZUSAIRGetConfigValue(@"contextCount") integerValue];
            cell.textLabel.text = @"Số tin nhắn ngữ cảnh";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%ld", (long)cnt];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView accessoryButtonTappedForRowWithIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section != 1) return;
    NSArray<NSDictionary *> *providers = ZUSAIRProvidersSnapshot();
    if (indexPath.row >= (NSInteger)providers.count) return;
    [self openProviderEditor:providers[indexPath.row]];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == 1) {
        NSArray<NSDictionary *> *providers = ZUSAIRProvidersSnapshot();
        if (indexPath.row < (NSInteger)providers.count) {
            NSString *pid = ZUSAIRStringVal(providers[indexPath.row][@"id"]);
            if (pid.length) {
                ZUSAIRSetConfigValue(@"activeProviderId", pid);
                [self.tableView reloadData];
            }
        } else if (indexPath.row == (NSInteger)providers.count) {
            [self openProviderEditor:nil];
        } else {
            [self runQATest];
        }
    } else if (indexPath.section == 2 && indexPath.row == 1) {
        ZUSAIRFriendWhitelistVC *vc = [ZUSAIRFriendWhitelistVC new];
        __weak typeof(self) weakSelf = self;
        vc.onChanged = ^{
            [weakSelf.tableView reloadData];
        };
        [self.navigationController pushViewController:vc animated:YES];
    } else if (indexPath.section == 3 && indexPath.row == 0) {
        ZUSAIRSystemPromptVC *vc = [ZUSAIRSystemPromptVC new];
        __weak typeof(self) weakSelf = self;
        vc.onSaved = ^{
            [weakSelf.tableView reloadData];
        };
        [self.navigationController pushViewController:vc animated:YES];
    } else if (indexPath.section == 3 && indexPath.row == 2) {
        [self chooseContextCount];
    }
}

- (void)openProviderEditor:(NSDictionary * _Nullable)provider {
    ZUSAIRProviderEditVC *editVC = [ZUSAIRProviderEditVC new];
    editVC.editingProvider = provider;
    __weak typeof(self) weakSelf = self;
    editVC.onSaved = ^{
        [weakSelf.tableView reloadData];
    };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:editVC];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)runQATest {
    NSArray<NSDictionary *> *providers = ZUSAIRProvidersSnapshot();
    NSString *activeId = ZUSAIRStringVal(ZUSAIRGetConfigValue(@"activeProviderId"));
    NSDictionary *current = nil;
    for (NSDictionary *p in providers) {
        if ([ZUSAIRStringVal(p[@"id"]) isEqualToString:activeId]) {
            current = p;
            break;
        }
    }
    if (!current && providers.count > 0) current = providers[0];

    if (!current) {
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Chưa có nhà cung cấp"
                                                                   message:@"Vui lòng thêm nhà cung cấp trước."
                                                            preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:a animated:YES completion:nil];
        return;
    }

    UIAlertController *loading = [UIAlertController alertControllerWithTitle:@"Đang kiểm tra..."
                                                                     message:[NSString stringWithFormat:@"%@ (%@)", current[@"name"], current[@"model"]]
                                                              preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:loading animated:YES completion:nil];

    NSString *pid = ZUSAIRStringVal(current[@"id"]);
    // Q&A Test: current provider ONLY, fixed sentence, NO system prompt
    NSArray *testMessages = @[ @{ @"role": @"user", @"content": ZUSAIRTestPromptText } ];
    ZUSAIRRequestSingleProvider(current, testMessages, ^(NSString *replyText, NSInteger httpStatus, NSString *errorMsg, NSTimeInterval elapsedSec) {
        if (replyText.length) {
            ZUSAIRUpdateProviderStatus(pid, @NO, @"");
        } else if (httpStatus == 401 || httpStatus == 403) {
            ZUSAIRUpdateProviderStatus(pid, @YES, errorMsg ?: @"401/403");
        } else {
            ZUSAIRUpdateProviderStatus(pid, nil, errorMsg ?: @"Error");
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            [loading dismissViewControllerAnimated:YES completion:^{
                [self.tableView reloadData];
                NSString *title = replyText.length
                    ? [NSString stringWithFormat:@"%@ (%.2fs)", @"Thành công", elapsedSec]
                    : [NSString stringWithFormat:@"%@ (%.2fs)", @"Thất bại", elapsedSec];
                NSString *body = replyText.length ? replyText : (errorMsg ?: @"Unknown error");
                UIAlertController *resAlert = [UIAlertController alertControllerWithTitle:title
                                                                                  message:body
                                                                           preferredStyle:UIAlertControllerStyleAlert];
                [resAlert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                [self presentViewController:resAlert animated:YES completion:nil];
            }];
        });
    });
}

- (void)chooseContextCount {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Số tin nhắn ngữ cảnh"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSNumber *num in @[ @4, @8, @12, @20 ]) {
        [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%ld %@", (long)num.integerValue, @"tin"]
                                                  style:UIAlertActionStyleDefault
                                                handler:^(__unused UIAlertAction *action) {
            ZUSAIRSetConfigValue(@"contextCount", num);
            [self.tableView reloadData];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = self.view;
    }
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)toggleSingleChat:(UISwitch *)sw { ZUSAIRSetConfigValue(@"singleChatEnabled", @(sw.isOn)); }
- (void)toggleGroupChat:(UISwitch *)sw { ZUSAIRSetConfigValue(@"groupChatEnabled", @(sw.isOn)); }
- (void)toggleGroupMention:(UISwitch *)sw { ZUSAIRSetConfigValue(@"groupOnlyWhenMentioned", @(sw.isOn)); }
- (void)toggleContext:(UISwitch *)sw { ZUSAIRSetConfigValue(@"contextEnabled", @(sw.isOn)); }

@end

#pragma mark - Config Presentation Entry Point (called from the ZUS panel)

void ZUSAIRPresentConfig(UIViewController *presenter) {
    if (!presenter) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        ZUSAIRSettingsViewController *vc = [ZUSAIRSettingsViewController new];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
        UINavigationBarAppearance *appearance = [UINavigationBarAppearance new];
        [appearance configureWithDefaultBackground];
        nav.navigationBar.standardAppearance = appearance;
        nav.navigationBar.scrollEdgeAppearance = appearance;
        nav.navigationBar.barStyle = UIBarStyleDefault;
        nav.navigationBar.tintColor = [UIColor systemBlueColor];
        [presenter presentViewController:nav animated:YES completion:nil];
    });
}

#pragma mark - Module Install

void ZUSAIRInstall(void) {
    if (ZUSAIRInstalled) return;
    ZUSAIRBootTimestamp = CACurrentMediaTime();

    Class convCls = NSClassFromString(@"ConversationModel");
    if (!convCls) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            ZUSAIRInstall();
        });
        return;
    }

    os_unfair_lock_lock(&ZUSAIRStateLock);
    ZUSAIREnsureConfigLoadedLocked();
    os_unfair_lock_unlock(&ZUSAIRStateLock);

    SEL sel = sel_registerName("insertIncomingMsg:completion:");
    Method m = class_getInstanceMethod(convCls, sel);
    if (m) {
        IMP orig = method_getImplementation(m);
        if (orig != (IMP)ZUSAIRHookInsertIncomingMsg) {
            ZUSAIROrigInsertIncomingMsg = (void (*)(id, SEL, id, id))orig;
            method_setImplementation(m, (IMP)ZUSAIRHookInsertIncomingMsg);
        }
    }

    // Also hook ChatDataFlow incoming entrypoints so messages received while chat VC is closed are never missed
    Class flowCls = NSClassFromString(@"ChatDataFlow");
    if (flowCls) {
        SEL addChatSel = sel_registerName("addChat:byUserId:willAlert:fromSrc:insertDBsuccess:insertDBFailure:");
        Method mAdd = class_getInstanceMethod(flowCls, addChatSel);
        if (mAdd) {
            IMP orig = method_getImplementation(mAdd);
            if (orig != (IMP)ZUSAIRHookAddChat) {
                ZUSAIROrigAddChat = (void (*)(id, SEL, id, id, BOOL, NSInteger, id, id))orig;
                method_setImplementation(mAdd, (IMP)ZUSAIRHookAddChat);
            }
        }
        SEL addChatsSel = sel_registerName("addChats:byUserId:willAlert:fromSrc:insertDBsuccess:insertDBFailure:");
        Method mAdds = class_getInstanceMethod(flowCls, addChatsSel);
        if (mAdds) {
            IMP orig = method_getImplementation(mAdds);
            if (orig != (IMP)ZUSAIRHookAddChats) {
                ZUSAIROrigAddChats = (void (*)(id, SEL, id, id, BOOL, NSInteger, id, id))orig;
                method_setImplementation(mAdds, (IMP)ZUSAIRHookAddChats);
            }
        }
    }

    ZUSAIRInstalled = YES;
    ZUSModLog(@"AI: đã cài móc phát hiện tin đến (công tắc ZUS=%d, nhà cung cấp=%lu)",
              ZUSAIRIsEnabled(),
              (unsigned long)ZUSAIRProvidersSnapshot().count);
}
