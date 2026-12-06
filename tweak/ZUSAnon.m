// ZUSAnon.m — Anonymous: sửa nội dung hiển thị cục bộ của tin nhắn (chỉ trên máy mình). Port vào ZUS 1.4.26 từ ZolaRK 1.0.0 (FadedRK), đã thích ứng: giao diện tiếng Việt, công tắc + log qua cầu nối ZUS.
#import "ZUSModBridge.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import <os/lock.h>

static NSInteger const ZUSAnonMenuType = 99001;
static NSString * const ZUSAnonEntryOrigKey = @"orig";
static NSString * const ZUSAnonEntryEditedKey = @"edited";

#pragma mark - Trạng thái toàn cục & IMP gốc

static os_unfair_lock ZUSAnonStoreLock = OS_UNFAIR_LOCK_INIT;
static NSMutableDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *ZUSAnonEditedMap = nil;
static NSHashTable *ZUSAnonTrackedEntities = nil;
static BOOL ZUSAnonInstalled = NO;

static id (*ZUSAnonOrigChatEntityMessage)(id, SEL) = NULL;
static void (*ZUSAnonOrigParseDBDict)(id, SEL, id) = NULL;
static id (*ZUSAnonOrigConvertCMessage)(id, SEL, id) = NULL;
static id (*ZUSAnonOrigParseContextViewModels)(id, SEL, id, id) = NULL;
static void (*ZUSAnonOrigDidTapItemType)(id, SEL, id, NSInteger) = NULL;
static void (*ZUSAnonOrigConfigContextCell)(id, SEL, id, id) = NULL;

// Khai báo trước (sửa lỗi build 1.4.29 — bài học #29): ZUSAnonSaveEditForKey gọi hàm này
// (dòng log thêm ở 1.4.28) TRƯỚC điểm định nghĩa ở dưới; thiếu khai báo là lỗi cứng -Werror.
static NSUInteger ZUSAnonEditedCount(void);

#pragma mark - KVC / Runtime an toàn

static id ZUSAnonSafeValueForKey(id obj, NSString *key) {
    if (!obj || !key.length) return nil;
    @try {
        return [obj valueForKey:key];
    } @catch (__unused NSException *e) {
        return nil;
    }
}

static void ZUSAnonSafeSetValueForKey(id obj, id value, NSString *key) {
    if (!obj || !key.length) return;
    @try {
        [obj setValue:value forKey:key];
    } @catch (__unused NSException *e) {
    }
}

static NSString *ZUSAnonStringValue(id value) {
    if (!value || value == [NSNull null]) return nil;
    if ([value isKindOfClass:[NSString class]]) return (NSString *)value;
    if ([value respondsToSelector:@selector(stringValue)]) {
        @try {
            return [value stringValue];
        } @catch (__unused NSException *e) {
            return nil;
        }
    }
    return nil;
}

static BOOL ZUSAnonValidText(NSString *s) {
    return [s isKindOfClass:[NSString class]] &&
           s.length > 0 &&
           ![s isEqualToString:@"<null>"] &&
           ![s isEqualToString:@"<Not Found>"];
}

static BOOL ZUSAnonBoolSelector(id obj, const char *selName) {
    if (!obj) return NO;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return NO;
    return ((BOOL (*)(id, SEL))objc_msgSend)(obj, sel);
}

static int64_t ZUSAnonInt64Selector(id obj, const char *selName) {
    if (!obj) return 0;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return 0;
    return ((int64_t (*)(id, SEL))objc_msgSend)(obj, sel);
}

static NSUInteger ZUSAnonUIntSelector(id obj, const char *selName) {
    if (!obj) return 0;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return 0;
    return ((NSUInteger (*)(id, SEL))objc_msgSend)(obj, sel);
}

static id ZUSAnonIdSelector(id obj, const char *selName) {
    if (!obj) return nil;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return nil;
    return ((id (*)(id, SEL))objc_msgSend)(obj, sel);
}

static void ZUSAnonVoidIdSelector(id obj, const char *selName, id arg) {
    if (!obj) return;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return;
    ((void (*)(id, SEL, id))objc_msgSend)(obj, sel, arg);
}

static void ZUSAnonVoidBoolSelector(id obj, const char *selName, BOOL arg) {
    if (!obj) return;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return;
    ((void (*)(id, SEL, BOOL))objc_msgSend)(obj, sel, arg);
}

static void ZUSAnonVoidNoArgSelector(id obj, const char *selName) {
    if (!obj) return;
    SEL sel = sel_registerName(selName);
    if (![obj respondsToSelector:sel]) return;
    ((void (*)(id, SEL))objc_msgSend)(obj, sel);
}

#pragma mark - Đọc nội dung thô của entity (không đệ quy vào móc)

// Đọc thẳng IMP gốc của -[ChatEntity message] (hoặc ivar) để không
// bao giờ tự gọi lại móc của chính mình.
static NSString *ZUSAnonRawEntityMessage(id entity) {
    if (!entity) return nil;
    if (ZUSAnonOrigChatEntityMessage) {
        id val = ZUSAnonOrigChatEntityMessage(entity, @selector(message));
        return ZUSAnonStringValue(val);
    }
    Ivar ivar = class_getInstanceVariable(object_getClass(entity), "message");
    if (ivar) {
        return ZUSAnonStringValue(object_getIvar(entity, ivar));
    }
    return ZUSAnonStringValue(ZUSAnonSafeValueForKey(entity, @"message"));
}

static void ZUSAnonWriteEntityMessageAndResetCaches(id entity, NSString *text) {
    if (!entity || !text) return;

    SEL setMsgSel = @selector(setMessage:);
    if ([entity respondsToSelector:setMsgSel]) {
        ((void (*)(id, SEL, id))objc_msgSend)(entity, setMsgSel, text);
    } else {
        Ivar ivar = class_getInstanceVariable(object_getClass(entity), "message");
        if (ivar) {
            object_setIvar(entity, ivar, text);
        } else {
            ZUSAnonSafeSetValueForKey(entity, text, @"message");
        }
    }

    // Xoá các cache chữ/bố cục suy ra trên ChatEntity để bong bóng
    // tính lại nội dung và chiều cao.
    ZUSAnonVoidIdSelector(entity, "set_cachedMentionParsedString:", nil);
    ZUSAnonVoidIdSelector(entity, "set_rtfMessage:", nil);
    ZUSAnonVoidBoolSelector(entity, "set_needUpdateSize:", YES);
    ZUSAnonVoidBoolSelector(entity, "set_shouldUpdateSubtitleParser:", YES);
}

static NSString *ZUSAnonKeyForChatEntity(id entity) {
    if (!entity) return nil;

    NSString *msgId = ZUSAnonStringValue(ZUSAnonIdSelector(entity, "messageId"));
    if (ZUSAnonValidText(msgId) && ![msgId isEqualToString:@"0"]) {
        return msgId;
    }

    int64_t globalId = ZUSAnonInt64Selector(entity, "globalId");
    if (globalId > 0) {
        return [NSString stringWithFormat:@"g_%lld", (long long)globalId];
    }

    int64_t clientId = ZUSAnonInt64Selector(entity, "clientId");
    if (clientId > 0) {
        return [NSString stringWithFormat:@"c_%lld", (long long)clientId];
    }

    NSString *msgKey = ZUSAnonStringValue(ZUSAnonIdSelector(entity, "getMessageKey"));
    if (ZUSAnonValidText(msgKey)) {
        return msgKey;
    }

    return nil;
}

static BOOL ZUSAnonIsEditableTextChatEntity(id entity) {
    if (!entity) return NO;
    if (!ZUSAnonKeyForChatEntity(entity).length) return NO;

    NSUInteger mediaType = ZUSAnonUIntSelector(entity, "mediatype");
    if (mediaType != 0) return NO;

    if (ZUSAnonBoolSelector(entity, "isPhotoType") ||
        ZUSAnonBoolSelector(entity, "isVideoType") ||
        ZUSAnonBoolSelector(entity, "isVoiceType") ||
        ZUSAnonBoolSelector(entity, "isFileType") ||
        ZUSAnonBoolSelector(entity, "isStickerMessage") ||
        ZUSAnonBoolSelector(entity, "isGifPhotoType") ||
        ZUSAnonBoolSelector(entity, "isDoodleType") ||
        ZUSAnonBoolSelector(entity, "isMessageCall") ||
        ZUSAnonBoolSelector(entity, "isMessageMultimedia")) {
        return NO;
    }

    NSString *raw = ZUSAnonRawEntityMessage(entity);
    return ZUSAnonValidText(raw);
}

#pragma mark - Kho lưu bền (Application Support/ZUS/EditedMessages.plist)

static NSURL *ZUSAnonStoreFileURL(void) {
    NSURL *base = [[[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory
                                                          inDomains:NSUserDomainMask] firstObject];
    NSURL *folder = [base URLByAppendingPathComponent:@"ZUS" isDirectory:YES];
    [[NSFileManager defaultManager] createDirectoryAtURL:folder
                             withIntermediateDirectories:YES
                                              attributes:nil
                                                   error:nil];
    return [folder URLByAppendingPathComponent:@"EditedMessages.plist"];
}

static void ZUSAnonEnsureStoreLoadedLocked(void) {
    if (!ZUSAnonTrackedEntities) {
        ZUSAnonTrackedEntities = [NSHashTable weakObjectsHashTable];
    }
    if (ZUSAnonEditedMap) return;

    ZUSAnonEditedMap = [NSMutableDictionary dictionary];
    NSURL *url = ZUSAnonStoreFileURL();
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (!data.length) return;

    id plist = [NSPropertyListSerialization propertyListWithData:data
                                                         options:NSPropertyListImmutable
                                                          format:nil
                                                           error:nil];
    if (![plist isKindOfClass:[NSDictionary class]]) return;

    [(NSDictionary *)plist enumerateKeysAndObjectsUsingBlock:^(id key, id obj, __unused BOOL *stop) {
        if (![key isKindOfClass:[NSString class]] || !((NSString *)key).length) return;
        if ([obj isKindOfClass:[NSDictionary class]]) {
            NSString *edited = ZUSAnonStringValue(obj[ZUSAnonEntryEditedKey]);
            NSString *orig = ZUSAnonStringValue(obj[ZUSAnonEntryOrigKey]);
            if (edited.length) {
                NSMutableDictionary *entry = [NSMutableDictionary dictionary];
                entry[ZUSAnonEntryEditedKey] = edited;
                if (orig) entry[ZUSAnonEntryOrigKey] = orig;
                ZUSAnonEditedMap[key] = [entry copy];
            }
        } else if ([obj isKindOfClass:[NSString class]] && ((NSString *)obj).length) {
            ZUSAnonEditedMap[key] = @{ ZUSAnonEntryEditedKey: obj };
        }
    }];
}

static void ZUSAnonPersistStoreLocked(void) {
    NSDictionary *snapshot = [ZUSAnonEditedMap copy];
    NSURL *url = ZUSAnonStoreFileURL();
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:snapshot
                                                              format:NSPropertyListBinaryFormat_v1_0
                                                             options:0
                                                               error:nil];
    if (data) {
        [data writeToURL:url atomically:YES];
    }
}

static NSDictionary<NSString *, NSString *> *ZUSAnonEntryForKey(NSString *key) {
    if (!key.length) return nil;
    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    NSDictionary<NSString *, NSString *> *entry = ZUSAnonEditedMap[key];
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
    return entry;
}

static void ZUSAnonTrackEntity(id entity) {
    if (!entity) return;
    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    [ZUSAnonTrackedEntities addObject:entity];
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
}

static void ZUSAnonSaveEditForKey(NSString *key, NSString *originalText, NSString *editedText) {
    if (!key.length || !editedText.length) return;
    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    NSDictionary<NSString *, NSString *> *existing = ZUSAnonEditedMap[key];
    NSString *preservedOrig = existing[ZUSAnonEntryOrigKey] ?: originalText;

    if (preservedOrig && [editedText isEqualToString:preservedOrig]) {
        [ZUSAnonEditedMap removeObjectForKey:key];
    } else {
        NSMutableDictionary *entry = [NSMutableDictionary dictionary];
        entry[ZUSAnonEntryEditedKey] = editedText;
        if (preservedOrig) {
            entry[ZUSAnonEntryOrigKey] = preservedOrig;
        }
        ZUSAnonEditedMap[key] = [entry copy];
    }
    ZUSAnonPersistStoreLocked();
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
    ZUSModLog(@"Anonymous: đã lưu bản sửa (khoá '%@', nội dung mới %lu ký tự, tổng %lu bản)",
              key, (unsigned long)editedText.length, (unsigned long)ZUSAnonEditedCount());
}

static NSString *ZUSAnonRemoveEditAndGetOriginalForKey(NSString *key) {
    if (!key.length) return nil;
    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    NSDictionary<NSString *, NSString *> *existing = ZUSAnonEditedMap[key];
    NSString *orig = existing[ZUSAnonEntryOrigKey];
    [ZUSAnonEditedMap removeObjectForKey:key];
    ZUSAnonPersistStoreLocked();
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
    return orig;
}

// Áp bản sửa đã lưu vào entity vừa được dựng (từ CSDL / đồng bộ) —
// chỉ khi công tắc Anonymous đang bật.
static void ZUSAnonApplyHydrationIfNeeded(id entity) {
    if (!entity) return;
    NSString *key = ZUSAnonKeyForChatEntity(entity);
    if (!key.length) return;

    NSDictionary<NSString *, NSString *> *entry = ZUSAnonEntryForKey(key);
    if (!entry) return;

    ZUSAnonTrackEntity(entity);
    if (!ZUSModEnabled(ZUSModFeatureAnon)) return;

    NSString *edited = entry[ZUSAnonEntryEditedKey];
    if (!edited.length) return;

    NSString *current = ZUSAnonRawEntityMessage(entity);
    if (![current isEqualToString:edited]) {
        ZUSAnonWriteEntityMessageAndResetCaches(entity, edited);
    }
}

static NSUInteger ZUSAnonEditedCount(void) {
    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    NSUInteger count = ZUSAnonEditedMap.count;
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
    return count;
}

#pragma mark - Điểm vào: xoá toàn bộ bản sửa

// Xoá mọi bản sửa đã lưu và khôi phục ngay các đối tượng tin đang
// sống trong bộ nhớ về nội dung gốc (gọi từ bảng ZUS).
void ZUSAnonClearAll(void) {
    NSArray *entities = nil;
    NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *oldSnapshot = nil;

    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    oldSnapshot = [ZUSAnonEditedMap copy];
    entities = ZUSAnonTrackedEntities.allObjects;
    [ZUSAnonEditedMap removeAllObjects];
    ZUSAnonPersistStoreLocked();
    os_unfair_lock_unlock(&ZUSAnonStoreLock);

    for (id entity in entities) {
        NSString *key = ZUSAnonKeyForChatEntity(entity);
        NSDictionary<NSString *, NSString *> *entry = key ? oldSnapshot[key] : nil;
        NSString *orig = entry[ZUSAnonEntryOrigKey];
        if (orig.length) {
            ZUSAnonWriteEntityMessageAndResetCaches(entity, orig);
        }
    }

    ZUSModLog(@"Anonymous: đã xoá toàn bộ %lu bản sửa, khôi phục nội dung gốc", (unsigned long)oldSnapshot.count);
}

#pragma mark - Biểu tượng Anonymous

// Biểu tượng Anonymous: ưu tiên icon thương hiệu riêng (người
// trùm mũ + AD, anh duyệt 2026-12-04) nhúng PNG ở dưới; không
// đọc được mới quay về SF Symbol (ảnh mẫu để Zalo tự nhuộm màu
// như các mục menu khác, thử lần lượt các ký hiệu).
static UIImage *ZUSAnonIconImage(CGSize targetSize) {
    static NSCache<NSString *, UIImage *> *iconCache = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        iconCache = [NSCache new];
    });

    CGFloat w = targetSize.width;
    CGFloat h = targetSize.height;
    if (w < 18.0 || w > 40.0) w = 24.0;
    if (h < 18.0 || h > 40.0) h = 24.0;
    CGFloat side = MAX(w, h);

    NSString *cacheKey = [NSString stringWithFormat:@"%.1fx%.1f", w, h];
    UIImage *cached = [iconCache objectForKey:cacheKey];
    if (cached) return cached;

    UIImage *img = nil;
    // 1.4.33 (phát hành lại): icon thương hiệu riêng — người
    // trùm mũ + AD do anh duyệt (2026-12-04), nhúng PNG thẳng
    // vào module. Đọc được thì dùng icon này; hỏng mới quay
    // về SF Symbol ở dưới.
    {
        static NSString *brandB64 = @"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";
        NSData *brandData = [[NSData alloc] initWithBase64EncodedString:brandB64 options:0];
        UIImage *brand = brandData ? [UIImage imageWithData:brandData] : nil;
        if (brand) {
            CGSize bsz = CGSizeMake(side, side);
            UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:bsz];
            img = [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
                [brand drawInRect:CGRectMake(0, 0, bsz.width, bsz.height)];
            }];
            if (img) [iconCache setObject:img forKey:cacheKey];
        }
    }
    if (!img) {
    for (NSString *name in @[@"theatermasks.fill", @"eyeglasses", @"eye.slash.fill"]) {
        img = [UIImage systemImageNamed:name];
        if (img) break;
    }
    if (img) {
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:side
                                                            weight:UIImageSymbolWeightRegular];
        UIImage *configured = [img imageByApplyingSymbolConfiguration:cfg];
        if (configured) img = configured;
        [iconCache setObject:img forKey:cacheKey];
    }
    }
    return img;
}

#pragma mark - Tính lại bố cục bong bóng & làm mới giao diện

static UIViewController *ZUSAnonFindChatViewController(UIView *sourceView, id fallbackDelegate) {
    Class baseChatCls = NSClassFromString(@"BaseChatTVC");
    UIResponder *responder = sourceView;
    while (responder) {
        if (baseChatCls && [responder isKindOfClass:baseChatCls]) {
            return (UIViewController *)responder;
        }
        responder = responder.nextResponder;
    }

    if (fallbackDelegate && baseChatCls && [fallbackDelegate isKindOfClass:baseChatCls]) {
        return (UIViewController *)fallbackDelegate;
    }

    // Dự phòng: đi lên tới UIViewController gần nhất.
    responder = sourceView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            return (UIViewController *)responder;
        }
        responder = responder.nextResponder;
    }
    return nil;
}

static UIViewController *ZUSAnonTopPresenter(UIViewController *preferred) {
    UIViewController *vc = preferred;
    if (!vc) {
        UIWindow *window = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            UIWindowScene *ws = (UIWindowScene *)scene;
            if (ws.activationState == UISceneActivationStateForegroundActive) {
                for (UIWindow *candidate in ws.windows) {
                    if (candidate.isKeyWindow) {
                        window = candidate;
                        break;
                    }
                }
            }
            if (window) break;
        }
        vc = window.rootViewController;
    }
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    return vc;
}

static void ZUSAnonRefreshMessageUI(id chatEntity, id talkItem, NSString *targetText, UIViewController *chatVC) {
    if (!chatEntity) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *msgId = ZUSAnonStringValue(ZUSAnonIdSelector(chatEntity, "messageId"));
        id dataSource = ZUSAnonIdSelector(chatVC, "dataSource");
        id processor = ZUSAnonIdSelector(chatVC, "dataSourceProcessor");

        id dsItem = nil;
        if (dataSource && msgId.length) {
            SEL findSel = sel_registerName("findItemByMessageId:keepGroupItem:");
            if ([dataSource respondsToSelector:findSel]) {
                dsItem = ((id (*)(id, SEL, id, BOOL))objc_msgSend)(dataSource, findSel, msgId, NO);
            }
        }

        id dsEntity = ZUSAnonIdSelector(dsItem, "chatEntity");
        if (dsEntity && dsEntity != chatEntity && targetText.length) {
            ZUSAnonTrackEntity(dsEntity);
            ZUSAnonWriteEntityMessageAndResetCaches(dsEntity, targetText);
        }

        // Đường chính: pipeline thay-item gốc của Zalo qua
        // ZXChatDataSourceProcessor — dựng lại MessageTableItem từ
        // ChatEntity (phân tích HTML + nhóm bong bóng + tính lại
        // chiều cao) rồi áp snapshot khác biệt một cách nguyên tử.
        SEL updateReplaceSel = sel_registerName("updateContentMessgageByReplaceItemWithMessageId:");
        SEL applySnapSel = sel_registerName("applySnapshot:animatingDifferences:");
        if (processor && dataSource && msgId.length &&
            [processor respondsToSelector:updateReplaceSel] &&
            [dataSource respondsToSelector:applySnapSel]) {
            id snapshot = ((id (*)(id, SEL, id))objc_msgSend)(processor, updateReplaceSel, msgId);
            if (snapshot) {
                ((void (*)(id, SEL, id, BOOL))objc_msgSend)(dataSource, applySnapSel, snapshot, NO);
                return;
            }
        }

        // Đường dự phòng (vd màn hình chi tiết): dựng lại bộ phân
        // tích của item theo cách gốc, không đụng vào ivar.
        id targetItem = dsItem ?: talkItem;
        if (targetItem) {
            NSString *displayText = nil;
            Class msgItemCls = NSClassFromString(@"MessageTableItem");
            SEL displaySel = sel_registerName("displayMessageForChatEntity:");
            if (msgItemCls && [msgItemCls respondsToSelector:displaySel]) {
                displayText = ZUSAnonStringValue(((id (*)(id, SEL, id))objc_msgSend)(msgItemCls, displaySel, chatEntity));
            }
            if (!displayText.length) {
                displayText = targetText ?: ZUSAnonRawEntityMessage(chatEntity);
            }

            ZUSAnonVoidIdSelector(targetItem, "updateBeforeReloadWithChat:", chatEntity);
            SEL createParserSel = sel_registerName("createParserForMessageItemWithText:allowParseAll:");
            if (displayText.length && [targetItem respondsToSelector:createParserSel]) {
                ((void (*)(id, SEL, id, BOOL))objc_msgSend)(targetItem, createParserSel, displayText, NO);
                ZUSAnonVoidNoArgSelector(targetItem, "parseMessageFontIfNeed");
            }
            ZUSAnonVoidNoArgSelector(targetItem, "parseHTMLParser");
        }

        if (!chatVC) return;

        SEL reloadChatsSel = sel_registerName("reloadChats:");
        SEL reloadTableSel = sel_registerName("reloadTableView");
        if ([chatVC respondsToSelector:reloadChatsSel]) {
            ((void (*)(id, SEL, id))objc_msgSend)(chatVC, reloadChatsSel, @[ chatEntity ]);
        } else if ([chatVC respondsToSelector:reloadTableSel]) {
            ((void (*)(id, SEL))objc_msgSend)(chatVC, reloadTableSel);
        }
    });
}

#pragma mark - Trang soạn sửa Anonymous

@interface ZUSAnonEditViewController : UIViewController
@property (nonatomic, copy) NSString *initialText;
@property (nonatomic, copy) NSString *originalTextIfEdited;
@property (nonatomic, copy) void (^onSave)(NSString *newText);
@property (nonatomic, copy) void (^onRestore)(void);
@end

@implementation ZUSAnonEditViewController {
    UITextView *_textView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.title = @"Anonymous";

    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Hủy"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(didTapCancel)];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Lưu"
                                         style:UIBarButtonItemStyleDone
                                        target:self
                                        action:@selector(didTapSave)];

    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12.0;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:safe.topAnchor constant:16.0],
        [stack.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16.0],
        [stack.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16.0],
    ]];

    UITextView *tv = [UITextView new];
    tv.text = self.initialText ?: @"";
    tv.font = [UIFont systemFontOfSize:16.0];
    tv.textColor = [UIColor labelColor];
    tv.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    tv.layer.cornerRadius = 12.0;
    tv.layer.masksToBounds = YES;
    tv.textContainerInset = UIEdgeInsetsMake(12.0, 10.0, 12.0, 10.0);
    tv.translatesAutoresizingMaskIntoConstraints = NO;
    [tv.heightAnchor constraintEqualToConstant:150.0].active = YES;
    [stack addArrangedSubview:tv];
    _textView = tv;

    if (self.originalTextIfEdited.length > 0) {
        UILabel *origLabel = [UILabel new];
        origLabel.numberOfLines = 2;
        origLabel.font = [UIFont systemFontOfSize:13.0];
        origLabel.textColor = [UIColor secondaryLabelColor];
        origLabel.text = [NSString stringWithFormat:@"%@%@",
                          @"Bản gốc: ",
                          self.originalTextIfEdited];
        [stack addArrangedSubview:origLabel];

        UIButton *restoreBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        [restoreBtn setTitle:@"Khôi phục bản gốc"
                    forState:UIControlStateNormal];
        restoreBtn.titleLabel.font = [UIFont systemFontOfSize:15.0 weight:UIFontWeightSemibold];
        [restoreBtn setTitleColor:[UIColor systemOrangeColor] forState:UIControlStateNormal];
        restoreBtn.backgroundColor = [[UIColor systemOrangeColor] colorWithAlphaComponent:0.12];
        restoreBtn.layer.cornerRadius = 10.0;
        restoreBtn.translatesAutoresizingMaskIntoConstraints = NO;
        [restoreBtn.heightAnchor constraintEqualToConstant:44.0].active = YES;
        [restoreBtn addTarget:self action:@selector(didTapRestore) forControlEvents:UIControlEventTouchUpInside];
        [stack addArrangedSubview:restoreBtn];
    }

    UILabel *hint = [UILabel new];
    hint.numberOfLines = 0;
    hint.font = [UIFont systemFontOfSize:12.0];
    hint.textColor = [UIColor tertiaryLabelColor];
    hint.text = @"Chỉ sửa nội dung hiển thị cục bộ, không gửi đến thiết bị khác, vẫn giữ sau khi khởi động lại.";
    [stack addArrangedSubview:hint];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [_textView becomeFirstResponder];
}

- (void)didTapCancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)didTapSave {
    NSString *newText = _textView.text ?: @"";
    if (!newText.length) {
        return;
    }
    void (^callback)(NSString *) = self.onSave;
    [self dismissViewControllerAnimated:YES completion:^{
        if (callback) callback(newText);
    }];
}

- (void)didTapRestore {
    void (^callback)(void) = self.onRestore;
    [self dismissViewControllerAnimated:YES completion:^{
        if (callback) callback();
    }];
}

@end

static void ZUSAnonPresentEditor(id chatEntity, id talkItem, UIViewController *chatVC) {
    if (!chatEntity) return;
    NSString *msgKey = ZUSAnonKeyForChatEntity(chatEntity);
    if (!msgKey.length) return;

    NSDictionary<NSString *, NSString *> *existing = ZUSAnonEntryForKey(msgKey);
    NSString *currentRaw = ZUSAnonRawEntityMessage(chatEntity);
    NSString *currentDisplayed = existing[ZUSAnonEntryEditedKey] ?: currentRaw ?: @"";
    NSString *trueOriginal = existing[ZUSAnonEntryOrigKey] ?: currentRaw;

    UIViewController *presenter = ZUSAnonTopPresenter(chatVC);
    ZUSModLog(@"Anonymous: mở trình sửa — khoá '%@', presenter=%@, chữ hiện tại %lu ký tự",
              msgKey, presenter ? @"có" : @"KHÔNG CÓ", (unsigned long)currentDisplayed.length);
    if (!presenter) return;

    ZUSAnonEditViewController *editor = [ZUSAnonEditViewController new];
    editor.initialText = currentDisplayed;
    editor.originalTextIfEdited = existing ? existing[ZUSAnonEntryOrigKey] : nil;

    editor.onSave = ^(NSString *newText) {
        ZUSAnonTrackEntity(chatEntity);
        ZUSAnonSaveEditForKey(msgKey, trueOriginal, newText);
        ZUSAnonWriteEntityMessageAndResetCaches(chatEntity, newText);
        ZUSAnonRefreshMessageUI(chatEntity, talkItem, newText, chatVC);
    };

    editor.onRestore = ^{
        NSString *orig = ZUSAnonRemoveEditAndGetOriginalForKey(msgKey);
        if (!orig.length) orig = trueOriginal;
        if (orig.length) {
            ZUSAnonWriteEntityMessageAndResetCaches(chatEntity, orig);
            ZUSAnonRefreshMessageUI(chatEntity, talkItem, orig, chatVC);
        }
    };

    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:editor];
    if (@available(iOS 15.0, *)) {
        UISheetPresentationController *sheet = nav.sheetPresentationController;
        if (sheet) {
            sheet.detents = @[
                [UISheetPresentationControllerDetent mediumDetent],
                [UISheetPresentationControllerDetent largeDetent]
            ];
            sheet.prefersGrabberVisible = YES;
        }
    }
    [presenter presentViewController:nav animated:YES completion:nil];
}

#pragma mark - Các hàm móc

// -[ChatEntity message]: khi Anonymous bật thì trả nội dung đã
// sửa; khi tắt, nếu nội dung thô đang là bản đã sửa (do hydration
// ghi trước đó) thì trả bản gốc để hiển thị đúng.
static id ZUSAnonHookChatEntityMessage(id self, SEL _cmd) {
    NSString *raw = ZUSAnonOrigChatEntityMessage ? ZUSAnonStringValue(ZUSAnonOrigChatEntityMessage(self, _cmd)) : nil;

    os_unfair_lock_lock(&ZUSAnonStoreLock);
    BOOL hasAny = (ZUSAnonEditedMap.count > 0);
    os_unfair_lock_unlock(&ZUSAnonStoreLock);
    if (!hasAny) return raw;

    NSString *key = ZUSAnonKeyForChatEntity(self);
    if (!key.length) return raw;

    NSDictionary<NSString *, NSString *> *entry = ZUSAnonEntryForKey(key);
    if (!entry) return raw;

    if (ZUSModEnabled(ZUSModFeatureAnon)) {
        NSString *edited = entry[ZUSAnonEntryEditedKey];
        return edited.length ? edited : raw;
    } else {
        NSString *orig = entry[ZUSAnonEntryOrigKey];
        if (orig.length && raw && [raw isEqualToString:entry[ZUSAnonEntryEditedKey]]) {
            return orig;
        }
        return raw;
    }
}

static void ZUSAnonHookParseDBDict(id self, SEL _cmd, id dict) {
    if (ZUSAnonOrigParseDBDict) {
        ZUSAnonOrigParseDBDict(self, _cmd, dict);
    }
    if (!ZUSModEnabled(ZUSModFeatureAnon)) return;
    ZUSAnonApplyHydrationIfNeeded(self);
}

static id ZUSAnonHookConvertCMessage(id self, SEL _cmd, id cMessage) {
    id entity = ZUSAnonOrigConvertCMessage ? ZUSAnonOrigConvertCMessage(self, _cmd, cMessage) : nil;
    if (!ZUSModEnabled(ZUSModFeatureAnon)) return entity;
    if (entity) {
        ZUSAnonApplyHydrationIfNeeded(entity);
    }
    return entity;
}

static id ZUSAnonHookParseContextViewModels(id self, SEL _cmd, id actions, id chat) {
    id result = ZUSAnonOrigParseContextViewModels ? ZUSAnonOrigParseContextViewModels(self, _cmd, actions, chat) : nil;
    // 1.4.28: chẩn đoán đường menu — bản 1.4.27 module này
    // không ghi log ở đây nên không biết móc có chạy, và
    // nếu chạy thì rớt ở cổng nào. Ghi 10 lần đầu: công
    // tắc, dạng kết quả, số mục, tin có sửa được không.
    // Chỉ ghi, không đổi luồng xử lý ở dưới.
    {
        static int zusAnonMenuLog = 0;
        if (zusAnonMenuLog < 10) {
            zusAnonMenuLog++;
            BOOL isArr = [result isKindOfClass:[NSArray class]];
            ZUSModLog(@"Anonymous: dò menu #%d — công tắc=%d, kết quả=%@ (%lu mục), tin sửa được=%d",
                      zusAnonMenuLog, (int)ZUSModEnabled(ZUSModFeatureAnon),
                      isArr ? @"NSArray" : (result ? NSStringFromClass(object_getClass(result)) : @"(nil)"),
                      isArr ? (unsigned long)[(NSArray *)result count] : 0UL,
                      isArr ? (int)ZUSAnonIsEditableTextChatEntity(chat) : 0);
        }
    }
    if (!ZUSModEnabled(ZUSModFeatureAnon)) return result;
    if (![result isKindOfClass:[NSArray class]]) return result;
    if (!ZUSAnonIsEditableTextChatEntity(chat)) return result;

    NSArray *models = (NSArray *)result;
    for (id item in models) {
        if (ZUSAnonInt64Selector(item, "menuType") == ZUSAnonMenuType) {
            return result;
        }
    }

    Class vmCls = NSClassFromString(@"ContextMenuViewModel");
    if (!vmCls) return result;

    id anonVM = [[vmCls alloc] init];
    if (!anonVM) return result;

    CGSize iconSize = CGSizeMake(24.0, 24.0);
    id templateVM = models.firstObject;
    if (templateVM) {
        id nativeIcon = ZUSAnonIdSelector(templateVM, "iconImage");
        if ([nativeIcon isKindOfClass:[UIImage class]]) {
            CGSize sz = ((UIImage *)nativeIcon).size;
            if (sz.width >= 16.0 && sz.height >= 16.0) {
                iconSize = sz;
            }
        }
        id textColor = ZUSAnonIdSelector(templateVM, "textColor");
        id disabledTextColor = ZUSAnonIdSelector(templateVM, "disabledTextColor");
        if (textColor) ZUSAnonVoidIdSelector(anonVM, "setTextColor:", textColor);
        if (disabledTextColor) ZUSAnonVoidIdSelector(anonVM, "setDisabledTextColor:", disabledTextColor);
        // Sao cả màu biểu tượng của mục mẫu để biểu tượng mẫu
        // (template) được Zalo nhuộm đồng bộ với các mục khác.
        id iconColor = ZUSAnonIdSelector(templateVM, "iconColor");
        id disabledIconColor = ZUSAnonIdSelector(templateVM, "disabledIconColor");
        if (iconColor) ZUSAnonVoidIdSelector(anonVM, "setIconColor:", iconColor);
        if (disabledIconColor) ZUSAnonVoidIdSelector(anonVM, "setDisabledIconColor:", disabledIconColor);

        SEL topPadSel = sel_registerName("topTextPadding");
        SEL setTopPadSel = sel_registerName("setTopTextPadding:");
        if ([templateVM respondsToSelector:topPadSel] && [anonVM respondsToSelector:setTopPadSel]) {
            double pad = ((double (*)(id, SEL))objc_msgSend)(templateVM, topPadSel);
            ((void (*)(id, SEL, double))objc_msgSend)(anonVM, setTopPadSel, pad);
        }
    }

    UIImage *anonImage = ZUSAnonIconImage(iconSize);
    ZUSAnonVoidIdSelector(anonVM, "setText:", @"Anonymous");
    ZUSAnonVoidIdSelector(anonVM, "setIconImage:", anonImage);
    ZUSAnonVoidIdSelector(anonVM, "setAccessibilityIdentifier:", @"zus_anonymous_edit_msg");

    SEL setTypeSel = sel_registerName("setMenuType:");
    if ([anonVM respondsToSelector:setTypeSel]) {
        ((void (*)(id, SEL, NSInteger))objc_msgSend)(anonVM, setTypeSel, ZUSAnonMenuType);
    }

    NSMutableArray *mutable = [models mutableCopy];
    [mutable addObject:anonVM];
    {
        static int zusAnonAddedLog = 0;
        if (zusAnonAddedLog < 10) {
            zusAnonAddedLog++;
            ZUSModLog(@"Anonymous: đã thêm mục Anonymous vào menu (lần #%d)", zusAnonAddedLog);
        }
    }
    return [mutable copy];
}

static void ZUSAnonHookConfigContextCell(id self, SEL _cmd, id model, id indexPath) {
    if (ZUSAnonOrigConfigContextCell) {
        ZUSAnonOrigConfigContextCell(self, _cmd, model, indexPath);
    }
    if (!ZUSModEnabled(ZUSModFeatureAnon)) return;
    if (!model) return;
    if (ZUSAnonInt64Selector(model, "menuType") != ZUSAnonMenuType) return;

    id iconBtn = ZUSAnonIdSelector(self, "iconButton");
    if ([iconBtn isKindOfClass:[UIButton class]]) {
        UIButton *btn = (UIButton *)iconBtn;
        id rawImg = ZUSAnonIdSelector(model, "iconImage");
        UIImage *img = [rawImg isKindOfClass:[UIImage class]]
            ? (UIImage *)rawImg
            : ZUSAnonIconImage(CGSizeMake(24.0, 24.0));
        if (img) {
            [btn setImage:img forState:UIControlStateNormal];
            [btn setImage:img forState:UIControlStateHighlighted];
        }
        btn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    }
}

static void ZUSAnonHookDidTapItemType(id self, SEL _cmd, id contextMenuView, NSInteger itemType) {
    if (itemType != ZUSAnonMenuType) {
        if (ZUSAnonOrigDidTapItemType) {
            ZUSAnonOrigDidTapItemType(self, _cmd, contextMenuView, itemType);
        }
        return;
    }

    id chatEntity = ZUSAnonIdSelector(self, "chatEntity") ?: ZUSAnonSafeValueForKey(contextMenuView, @"_chatEntity");
    id talkItem = ZUSAnonIdSelector(self, "longpressItem")
        ?: ZUSAnonIdSelector(self, "item")
        ?: ZUSAnonSafeValueForKey(contextMenuView, @"_nodeModel");
    id btnDelegate = ZUSAnonIdSelector(self, "delegate");
    UIViewController *chatVC = ZUSAnonFindChatViewController([self isKindOfClass:[UIView class]] ? (UIView *)self : nil, btnDelegate);

    BOOL enabled = ZUSModEnabled(ZUSModFeatureAnon);
    ZUSModLog(@"Anonymous: đã chạm mục Anonymous — entity=%@, item=%@, công tắc=%d",
              chatEntity ? NSStringFromClass(object_getClass(chatEntity)) : @"(nil)",
              talkItem ? NSStringFromClass(object_getClass(talkItem)) : @"(nil)",
              (int)enabled);
    void (^openEditor)(void) = ^{
        if (!enabled) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            ZUSAnonPresentEditor(chatEntity, talkItem, chatVC);
        });
    };

    SEL hideSel = sel_registerName("hideWithCompletion:animation:");
    if (contextMenuView && [contextMenuView respondsToSelector:hideSel]) {
        ((void (*)(id, SEL, void (^)(void), BOOL))objc_msgSend)(contextMenuView, hideSel, openEditor, YES);
    } else {
        if ([contextMenuView isKindOfClass:[UIView class]]) {
            [(UIView *)contextMenuView removeFromSuperview];
        }
        openEditor();
    }
}

#pragma mark - Swizzle thuần runtime

// Chỉ thay IMP khi method thật sự tồn tại trên class (kiểm tra
// trước bằng class_getInstanceMethod / class_getClassMethod).
static BOOL ZUSAnonSwizzleInstance(Class cls, SEL sel, IMP replacement, IMP *outOrig) {
    if (!cls || !sel || !replacement) return NO;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return NO;
    IMP orig = method_getImplementation(m);
    if (orig == replacement) return YES;
    if (outOrig) *outOrig = orig;
    method_setImplementation(m, replacement);
    return YES;
}

static BOOL ZUSAnonSwizzleClass(Class cls, SEL sel, IMP replacement, IMP *outOrig) {
    if (!cls || !sel || !replacement) return NO;
    Class meta = object_getClass(cls);
    Method m = class_getClassMethod(cls, sel);
    if (!m || !meta) return NO;
    IMP orig = method_getImplementation(m);
    if (orig == replacement) return YES;
    if (outOrig) *outOrig = orig;
    method_setImplementation(m, replacement);
    return YES;
}

#pragma mark - Điểm vào: lắp module

void ZUSAnonInstall(void) {
    if (ZUSAnonInstalled) return;

    Class chatEntityCls = NSClassFromString(@"ChatEntity");
    Class menuHelperCls = NSClassFromString(@"ContextMenuHelper");
    Class menuBtnCls = NSClassFromString(@"MenuButton");

    if (!chatEntityCls || !menuHelperCls || !menuBtnCls) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            ZUSAnonInstall();
        });
        return;
    }

    os_unfair_lock_lock(&ZUSAnonStoreLock);
    ZUSAnonEnsureStoreLoadedLocked();
    os_unfair_lock_unlock(&ZUSAnonStoreLock);

    ZUSAnonSwizzleInstance(chatEntityCls,
                           @selector(message),
                           (IMP)ZUSAnonHookChatEntityMessage,
                           (IMP *)&ZUSAnonOrigChatEntityMessage);

    ZUSAnonSwizzleInstance(chatEntityCls,
                           sel_registerName("_parseDBPropertiesFromDBDict:"),
                           (IMP)ZUSAnonHookParseDBDict,
                           (IMP *)&ZUSAnonOrigParseDBDict);

    Class chatDataMgrCls = NSClassFromString(@"ChatDataManager");
    if (chatDataMgrCls) {
        ZUSAnonSwizzleInstance(chatDataMgrCls,
                               sel_registerName("convertToChatEntityFromCMessage:"),
                               (IMP)ZUSAnonHookConvertCMessage,
                               (IMP *)&ZUSAnonOrigConvertCMessage);
    }

    ZUSAnonSwizzleClass(menuHelperCls,
                        sel_registerName("parseToContextViewModels:chat:"),
                        (IMP)ZUSAnonHookParseContextViewModels,
                        (IMP *)&ZUSAnonOrigParseContextViewModels);

    ZUSAnonSwizzleInstance(menuBtnCls,
                        sel_registerName("contextMenuView:didTapAtItemType:"),
                        (IMP)ZUSAnonHookDidTapItemType,
                        (IMP *)&ZUSAnonOrigDidTapItemType);

    Class menuCellCls = NSClassFromString(@"ContextMenuCollectionViewCell");
    if (menuCellCls) {
        ZUSAnonSwizzleInstance(menuCellCls,
                               sel_registerName("configCell:atIndexPath:"),
                               (IMP)ZUSAnonHookConfigContextCell,
                               (IMP *)&ZUSAnonOrigConfigContextCell);
    }

    ZUSAnonInstalled = YES;
    ZUSModLog(@"Anonymous: đã lắp móc xong (%lu bản sửa đã lưu)", (unsigned long)ZUSAnonEditedCount());
}
