// ZUSVoice.m — Kho Giọng: gửi file nhạc thành tin thoại Zalo. Port vào ZUS 1.4.26 từ ZolaRK 1.0.0 (FadedRK), đã thích ứng: giao diện tiếng Việt, công tắc + log qua cầu nối ZUS, quản lý gói qua bảng ZUS.
//
// File gồm hai phần, giữ nguyên cấu trúc của bản gốc:
//   Phần 1 — ZUSVoicePCMInjector: tiêm luồng PCM của tệp âm thanh
//            vào đường micro của Zalo (móc AVAudioSinkNode /
//            AVAudioEngine + các nút của VoiceBoard) để Zalo tự
//            mã hoá AAC và tải lên như một tin thoại ghi âm thật.
//   Phần 2 — Kho Giọng: thư viện gói thoại (nhập tệp/ZIP, nghe
//            thử, vuốt xoá), ô "Kho Giọng" trong menu "+" của
//            khung chat, và móc đổi thời lượng hiển thị của
//            tin thoại gửi đi (chỉ khi bật tuỳ chọn, và không áp
//            dụng trong lúc đang gửi gói thoại).
// Mọi móc đều là runtime thuần (method_setImplementation, có
// kiểm tra tồn tại trước), và thoát sớm ngay khi công tắc Kho
// Giọng đang tắt.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <AudioToolbox/AudioToolbox.h>
#import <CoreAudio/CoreAudioTypes.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <mach/mach_time.h>
#import <objc/runtime.h>
#import <os/lock.h>
#import <stdatomic.h>
#import <unistd.h>
#import <zlib.h>
#import <string.h>
#import <math.h>
#import <stdint.h>
#import <stdbool.h>

#import "ZUSModBridge.h"

// ============================================================================
// Phần 1 — ZUSVoicePCMInjector (injector tiêm PCM)
// ============================================================================

@interface ZUSVoicePCMInjector : NSObject

/// Gắn toàn bộ móc âm thanh & VoiceBoard bằng runtime thuần
/// (an toàn khi gọi nhiều lần).
+ (BOOL)installHooks;

/// Có gói thoại đang được nạp tiêm / đang xả / đang chờ gửi xong hay không.
+ (BOOL)isVoicePackSendInProgress;

/// Giải mã tệp âm thanh ở luồng nền thành PCM 48kHz Mono Float32,
/// nạp sẵn sàng tiêm một lần, và tự khởi động ghi âm gốc của
/// VoiceBoard + xả gửi nếu được. Completion luôn gọi trên main thread:
///   - autoTriggered == YES: ghi âm gốc đã tự bắt đầu (không cần giữ nút).
///   - autoTriggered == NO && error == nil: gói thoại đã sẵn sàng;
///     người dùng nhấn ngắn nút micro gốc để gửi.
///   - error != nil: giải mã/chuẩn bị thất bại.
+ (void)prepareAndSendVoicePackAtURL:(NSURL *)fileURL
                      chatController:(nullable UIViewController *)chatController
                          completion:(void (^)(BOOL autoTriggered, NSString * _Nullable errorMessage))completion;

/// Huỷ mọi gói thoại đang nạp và khôi phục micro thật ngay lập tức.
+ (void)cancelAndReset;

@end

#define ZUSVOICE_PCM_TARGET_RATE 48000.0
#define ZUSVOICE_PCM_MAX_SECONDS 300.0

// ============================================================================
// Trạng thái PCM & phiên gói thoại một lần (an toàn đa luồng)
// ============================================================================

static os_unfair_lock gZUSVoicePCMLock = OS_UNFAIR_LOCK_INIT;
static float *gZUSVoicePCMBuffer = NULL;
static size_t gZUSVoicePCMTotalFrames = 0;
static double gZUSVoicePCMSourceRate = ZUSVOICE_PCM_TARGET_RATE;
static double gZUSVoicePCMCursor = 0.0;

static _Atomic BOOL gZUSVoiceInjectorArmed = NO;        // Đang thay âm thanh cho lần ghi tiếp theo/hiện tại
static _Atomic BOOL gZUSVoiceSendInProgress = NO;       // Bảo vệ thời lượng gói thoại cho tới khi gửi xong
static _Atomic BOOL gZUSVoiceAutoSendActive = NO;       // Phiên hiện tại được kích hoạt bằng code
static _Atomic double gZUSVoiceActiveEngineRate = ZUSVOICE_PCM_TARGET_RATE;
static _Atomic uint64_t gZUSVoiceSessionGeneration = 0;

static os_unfair_lock gZUSVoiceSessionLock = OS_UNFAIR_LOCK_INIT;
static AVAudioSinkNodeReceiverBlock gZUSVoiceActiveOrigBlock = nil;
static AudioTimeStamp gZUSVoiceLastTimestamp = {0};
static AVAudioFrameCount gZUSVoiceLastFrameCount = 1024;
static UInt32 gZUSVoiceLastChannels = 1;
static __weak id gZUSVoiceAutoViewModel = nil;
static __weak UIView *gZUSVoiceAutoBoardView = nil;
static _Atomic BOOL gZUSVoiceHasHardwareFrame = NO;
static _Atomic BOOL gZUSVoiceBursting = NO;
static _Atomic BOOL gZUSVoiceSessionFlushed = YES;
static _Atomic BOOL gZUSVoiceAutoStopScheduled = NO;
static _Atomic BOOL gZUSVoiceEngineStoppedAfterFlush = NO;

static dispatch_queue_t ZUSVoiceBurstQueue(void) {
    static dispatch_queue_t queue = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = dispatch_queue_create("com.anhdang.zus.voice.pcm.burst", DISPATCH_QUEUE_SERIAL);
    });
    return queue;
}

static dispatch_queue_t ZUSVoiceDecodeQueue(void) {
    static dispatch_queue_t queue = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = dispatch_queue_create("com.anhdang.zus.voice.pcm.decode", DISPATCH_QUEUE_SERIAL);
    });
    return queue;
}

// ============================================================================
// IMP gốc (runtime thuần, không Substrate)
// ============================================================================

typedef void * (*ZUSVoiceOrigInitReceiverIMP)(void *selfPtr, SEL _cmd, AVAudioSinkNodeReceiverBlock receiverBlock);
static ZUSVoiceOrigInitReceiverIMP gZUSVoiceOrigInitReceiverBlock = NULL;

typedef BOOL (*ZUSVoiceOrigStartEngineIMP)(id self, SEL _cmd, NSError * __autoreleasing *outError);
static ZUSVoiceOrigStartEngineIMP gZUSVoiceOrigStartEngine = NULL;

typedef void (*ZUSVoiceOrigStopEngineIMP)(id self, SEL _cmd);
static ZUSVoiceOrigStopEngineIMP gZUSVoiceOrigStopEngine = NULL;

typedef void (*ZUSVoiceOrigVoidIdIMP)(id self, SEL _cmd, id arg0);
static ZUSVoiceOrigVoidIdIMP gZUSVoiceOrigLongPress = NULL;
static ZUSVoiceOrigVoidIdIMP gZUSVoiceOrigMiddleTap = NULL;
static ZUSVoiceOrigVoidIdIMP gZUSVoiceOrigRightTap = NULL;

typedef void (*ZUSVoiceOrigVoidIMP)(id self, SEL _cmd);
static ZUSVoiceOrigVoidIMP gZUSVoiceOrigForceStopSend = NULL;

typedef double (*ZUSVoiceOrigMinDurationIMP)(id self, SEL _cmd);
static ZUSVoiceOrigMinDurationIMP gZUSVoiceOrigMinDuration = NULL;

typedef void (*ZUSVoiceOrigUploadDoneIMP)(id self, SEL _cmd, id uploader, id cfg, id linkOrError);
static ZUSVoiceOrigUploadDoneIMP gZUSVoiceOrigUploadDidFinish = NULL;
static ZUSVoiceOrigUploadDoneIMP gZUSVoiceOrigUploadDidFail = NULL;

static BOOL gZUSVoiceSinkHookInstalled = NO;
static BOOL gZUSVoiceEngineStartHookInstalled = NO;
static BOOL gZUSVoiceEngineStopHookInstalled = NO;
static BOOL gZUSVoiceLongPressHookInstalled = NO;
static BOOL gZUSVoiceMiddleTapHookInstalled = NO;
static BOOL gZUSVoiceRightTapHookInstalled = NO;
static BOOL gZUSVoiceForceStopHookInstalled = NO;
static BOOL gZUSVoiceMinDurationHookInstalled = NO;
static BOOL gZUSVoiceUploadFinishHookInstalled = NO;
static BOOL gZUSVoiceUploadFailHookInstalled = NO;

// ============================================================================
// Hàm phụ nội bộ
// ============================================================================

static Method ZUSVoiceFindDirectInstanceMethod(Class cls, SEL selector) {
    if (!cls || !selector) return NULL;
    unsigned int count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    Method found = NULL;
    for (unsigned int i = 0; i < count; i++) {
        if (method_getName(methods[i]) == selector) {
            found = methods[i];
            break;
        }
    }
    free(methods);
    return found;
}

static void ZUSVoiceDisarmAudioInjectionOnly(void) {
    atomic_store(&gZUSVoiceInjectorArmed, NO);
    atomic_store(&gZUSVoiceAutoSendActive, NO);
    atomic_store(&gZUSVoiceAutoStopScheduled, NO);
    atomic_store(&gZUSVoiceBursting, NO);
    atomic_store(&gZUSVoiceSessionFlushed, YES);

    os_unfair_lock_lock(&gZUSVoicePCMLock);
    if (gZUSVoicePCMBuffer) {
        free(gZUSVoicePCMBuffer);
        gZUSVoicePCMBuffer = NULL;
    }
    gZUSVoicePCMTotalFrames = 0;
    gZUSVoicePCMCursor = 0.0;
    os_unfair_lock_unlock(&gZUSVoicePCMLock);

    os_unfair_lock_lock(&gZUSVoiceSessionLock);
    gZUSVoiceActiveOrigBlock = nil;
    gZUSVoiceAutoViewModel = nil;
    gZUSVoiceAutoBoardView = nil;
    os_unfair_lock_unlock(&gZUSVoiceSessionLock);
}

static void ZUSVoiceFinishVoicePackLifecycle(uint64_t expectedGen) {
    if (expectedGen != 0 && atomic_load(&gZUSVoiceSessionGeneration) != expectedGen) {
        return;
    }
    ZUSVoiceDisarmAudioInjectionOnly();
    atomic_store(&gZUSVoiceSendInProgress, NO);
}

static uint64_t ZUSVoiceNanosecondsToHostTicks(double nanoseconds) {
    static mach_timebase_info_data_t tb = {0, 0};
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mach_timebase_info(&tb);
    });
    if (tb.numer == 0) return 0;
    return (uint64_t)((nanoseconds * (double)tb.denom) / (double)tb.numer);
}

static BOOL ZUSVoiceFillPCMFloat32(float *outSamples, AVAudioFrameCount frameCount, BOOL allowBlockingLock) {
    if (!outSamples || frameCount == 0) return NO;

    if (allowBlockingLock) {
        os_unfair_lock_lock(&gZUSVoicePCMLock);
    } else if (!os_unfair_lock_trylock(&gZUSVoicePCMLock)) {
        memset(outSamples, 0, frameCount * sizeof(float));
        return NO;
    }

    if (!gZUSVoicePCMBuffer || gZUSVoicePCMTotalFrames == 0) {
        os_unfair_lock_unlock(&gZUSVoicePCMLock);
        memset(outSamples, 0, frameCount * sizeof(float));
        return NO;
    }

    double engineRate = atomic_load(&gZUSVoiceActiveEngineRate);
    if (!isfinite(engineRate) || engineRate < 8000.0) engineRate = ZUSVOICE_PCM_TARGET_RATE;
    double step = gZUSVoicePCMSourceRate / engineRate;
    BOOL consumedAny = NO;

    for (AVAudioFrameCount i = 0; i < frameCount; i++) {
        size_t idx = (size_t)gZUSVoicePCMCursor;
        if (idx >= gZUSVoicePCMTotalFrames) {
            outSamples[i] = 0.0f;
        } else {
            consumedAny = YES;
            if (step == 1.0 || idx + 1 >= gZUSVoicePCMTotalFrames) {
                outSamples[i] = gZUSVoicePCMBuffer[idx];
            } else {
                double frac = gZUSVoicePCMCursor - (double)idx;
                outSamples[i] = (float)(gZUSVoicePCMBuffer[idx] * (1.0 - frac) + gZUSVoicePCMBuffer[idx + 1] * frac);
            }
            gZUSVoicePCMCursor += step;
        }
    }

    os_unfair_lock_unlock(&gZUSVoicePCMLock);
    return consumedAny;
}

/// Vòng xả nhanh (PHẢI chạy ngoài main thread, ví dụ trên ZUSVoiceBurstQueue).
static void ZUSVoiceRunBurstFlushOnCurrentThread(void) {
    if (!atomic_load(&gZUSVoiceInjectorArmed)) return;

    BOOL expected = NO;
    if (!atomic_compare_exchange_strong(&gZUSVoiceSessionFlushed, &expected, YES)) {
        return;
    }

    atomic_store(&gZUSVoiceBursting, YES);
    usleep(5000); // chờ 5ms cho callback âm thanh phần cứng đang bay kịp xong

    os_unfair_lock_lock(&gZUSVoiceSessionLock);
    AVAudioSinkNodeReceiverBlock origBlock = gZUSVoiceActiveOrigBlock;
    AudioTimeStamp ts = gZUSVoiceLastTimestamp;
    AVAudioFrameCount frameCount = gZUSVoiceLastFrameCount;
    UInt32 channels = gZUSVoiceLastChannels;
    os_unfair_lock_unlock(&gZUSVoiceSessionLock);

    if (!origBlock) {
        atomic_store(&gZUSVoiceBursting, NO);
        return;
    }

    if (frameCount == 0 || frameCount > 4096) frameCount = 1024;
    if (channels == 0) channels = 1;

    os_unfair_lock_lock(&gZUSVoicePCMLock);
    double startCursor = gZUSVoicePCMCursor;
    size_t totalFrames = gZUSVoicePCMTotalFrames;
    os_unfair_lock_unlock(&gZUSVoicePCMLock);

    if (totalFrames == 0 || startCursor >= (double)totalFrames) {
        atomic_store(&gZUSVoiceBursting, NO);
        return;
    }

    double engineRate = atomic_load(&gZUSVoiceActiveEngineRate);
    if (!isfinite(engineRate) || engineRate < 8000.0) engineRate = ZUSVOICE_PCM_TARGET_RATE;

    if (!atomic_load(&gZUSVoiceHasHardwareFrame)) {
        memset(&ts, 0, sizeof(ts));
        ts.mSampleTime = 0.0;
        ts.mHostTime = mach_absolute_time();
        ts.mRateScalar = 1.0;
        ts.mFlags = kAudioTimeStampSampleTimeValid | kAudioTimeStampHostTimeValid | kAudioTimeStampRateScalarValid;
    }

    double blockDurationNs = ((double)frameCount / engineRate) * 1e9;
    uint64_t hostTickStep = ZUSVoiceNanosecondsToHostTicks(blockDurationNs);

    float fakeSamples[4096];
    UInt32 burstBlocks = 0;

    while (1) {
        if (!ZUSVoiceFillPCMFloat32(fakeSamples, frameCount, YES)) {
            break;
        }

        ts.mSampleTime += (double)frameCount;
        if (ts.mFlags & kAudioTimeStampHostTimeValid) {
            ts.mHostTime += hostTickStep;
        }

        AudioBufferList fakeList;
        fakeList.mNumberBuffers = 1;
        fakeList.mBuffers[0].mNumberChannels = channels;
        fakeList.mBuffers[0].mDataByteSize = frameCount * sizeof(float);
        fakeList.mBuffers[0].mData = fakeSamples;

        origBlock(&ts, frameCount, &fakeList);
        burstBlocks++;

        // Mỗi 16 khối (~0,34 giây âm thanh) nghỉ 3ms để AACAudioEncoder &
        // VoiceContinuousUploader xả kịp, tránh rớt đoạn.
        if ((burstBlocks % 16) == 0) {
            usleep(3000);
        }
    }

    // Chờ hàng đợi mã hoá nối tiếp kịp mã hoá các gói AAC cuối trước khi stop/isEnded
    usleep(150000);
    atomic_store(&gZUSVoiceBursting, NO);
}

static void ZUSVoiceTriggerAutoBurstAndStop(uint64_t generation) {
    dispatch_async(ZUSVoiceBurstQueue(), ^{
        if (atomic_load(&gZUSVoiceSessionGeneration) != generation || !atomic_load(&gZUSVoiceInjectorArmed)) {
            return;
        }

        ZUSVoiceRunBurstFlushOnCurrentThread();
        atomic_store(&gZUSVoiceEngineStoppedAfterFlush, NO);

        dispatch_async(dispatch_get_main_queue(), ^{
            if (atomic_load(&gZUSVoiceSessionGeneration) != generation) return;

            os_unfair_lock_lock(&gZUSVoiceSessionLock);
            id viewModel = gZUSVoiceAutoViewModel;
            UIView *boardView = gZUSVoiceAutoBoardView;
            os_unfair_lock_unlock(&gZUSVoiceSessionLock);

            SEL forceStopSel = sel_registerName("forceStopRecordingByTappingSend");
            if (viewModel && [viewModel respondsToSelector:forceStopSel]) {
                ((void (*)(id, SEL))[viewModel methodForSelector:forceStopSel])(viewModel, forceStopSel);
            }

            // Dự phòng an toàn: nếu forceStopRecordingByTappingSend không dừng
            // engine trong 300ms (ví dụ trạng thái board khác), chạm thẳng nút
            // gửi của VoiceBoard.
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(300 * NSEC_PER_MSEC)),
                           dispatch_get_main_queue(), ^{
                if (atomic_load(&gZUSVoiceSessionGeneration) != generation) return;
                if (atomic_load(&gZUSVoiceEngineStoppedAfterFlush)) return;

                SEL rightTapSel = sel_registerName("rightButtonTappedWithSender:");
                if (boardView && [boardView respondsToSelector:rightTapSel]) {
                    ((void (*)(id, SEL, id))[boardView methodForSelector:rightTapSel])(boardView, rightTapSel, nil);
                }
            });
        });
    });
}

// ============================================================================
// Các hàm móc của injector (runtime thuần)
// ============================================================================

static BOOL ZUSVoiceHookStartEngine(id self, SEL _cmd, NSError * __autoreleasing *outError) {
    BOOL ok = gZUSVoiceOrigStartEngine ? gZUSVoiceOrigStartEngine(self, _cmd, outError) : NO;
    if (ok && [self isKindOfClass:[AVAudioEngine class]]) {
        AVAudioInputNode *inputNode = ((AVAudioEngine *)self).inputNode;
        AVAudioFormat *outFmt = inputNode ? [inputNode outputFormatForBus:0] : nil;
        if (outFmt && isfinite(outFmt.sampleRate) && outFmt.sampleRate >= 8000.0) {
            atomic_store(&gZUSVoiceActiveEngineRate, outFmt.sampleRate);
        }
    }
    return ok;
}

static void ZUSVoiceHookStopEngine(id self, SEL _cmd) {
    if (gZUSVoiceOrigStopEngine) {
        gZUSVoiceOrigStopEngine(self, _cmd);
    }

    if (atomic_load(&gZUSVoiceInjectorArmed) && atomic_load(&gZUSVoiceHasHardwareFrame) && !atomic_load(&gZUSVoiceSessionFlushed)) {
        // Dự phòng: một đường khác đã dừng engine mà không qua móc UI của mình
        if ([NSThread isMainThread]) {
            dispatch_semaphore_t sem = dispatch_semaphore_create(0);
            dispatch_async(ZUSVoiceBurstQueue(), ^{
                ZUSVoiceRunBurstFlushOnCurrentThread();
                dispatch_semaphore_signal(sem);
            });
            dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)));
        } else {
            ZUSVoiceRunBurstFlushOnCurrentThread();
        }
    }

    if (atomic_load(&gZUSVoiceSessionFlushed)) {
        atomic_store(&gZUSVoiceEngineStoppedAfterFlush, YES);
    }

    // Ngừng thu âm giả ngay sau khi engine dừng để lần chạm micro sau dùng micro thật.
    // Giữ gZUSVoiceSendInProgress thêm một lúc cho tới khi upload/addSendingVoice xong (hoặc hết giờ).
    if (atomic_load(&gZUSVoiceInjectorArmed)) {
        uint64_t gen = atomic_load(&gZUSVoiceSessionGeneration);
        ZUSVoiceDisarmAudioInjectionOnly();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)),
                       dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
            ZUSVoiceFinishVoicePackLifecycle(gen);
        });
    }
}

static void *ZUSVoiceHookInitWithReceiverBlock(void *selfPtr, SEL _cmd, AVAudioSinkNodeReceiverBlock receiverBlock) {
    if (!receiverBlock || !gZUSVoiceOrigInitReceiverBlock) {
        return gZUSVoiceOrigInitReceiverBlock ? gZUSVoiceOrigInitReceiverBlock(selfPtr, _cmd, receiverBlock) : NULL;
    }

    AVAudioSinkNodeReceiverBlock origBlock = [receiverBlock copy];

    // Nếu một gói thoại đang được nạp, gắn phiên AVAudioSinkNode này vào nó
    if (atomic_load(&gZUSVoiceInjectorArmed)) {
        os_unfair_lock_lock(&gZUSVoicePCMLock);
        gZUSVoicePCMCursor = 0.0;
        os_unfair_lock_unlock(&gZUSVoicePCMLock);

        os_unfair_lock_lock(&gZUSVoiceSessionLock);
        gZUSVoiceActiveOrigBlock = origBlock;
        memset(&gZUSVoiceLastTimestamp, 0, sizeof(gZUSVoiceLastTimestamp));
        gZUSVoiceLastFrameCount = 1024;
        gZUSVoiceLastChannels = 1;
        os_unfair_lock_unlock(&gZUSVoiceSessionLock);

        atomic_store(&gZUSVoiceHasHardwareFrame, NO);
        atomic_store(&gZUSVoiceBursting, NO);
        atomic_store(&gZUSVoiceSessionFlushed, NO);
        atomic_store(&gZUSVoiceAutoStopScheduled, NO);
        atomic_store(&gZUSVoiceEngineStoppedAfterFlush, NO);
    }

    uint64_t boundGen = atomic_load(&gZUSVoiceSessionGeneration);

    AVAudioSinkNodeReceiverBlock wrappedBlock = ^OSStatus(const AudioTimeStamp *timestamp,
                                                          AVAudioFrameCount frameCount,
                                                          const AudioBufferList *inputData) {
        if (!atomic_load(&gZUSVoiceInjectorArmed) || atomic_load(&gZUSVoiceSessionGeneration) != boundGen) {
            return origBlock(timestamp, frameCount, inputData);
        }

        if (atomic_load(&gZUSVoiceBursting) || atomic_load(&gZUSVoiceSessionFlushed)) {
            return noErr;
        }

        if (!inputData || inputData->mNumberBuffers == 0 || frameCount == 0) {
            return origBlock(timestamp, frameCount, inputData);
        }

        UInt32 bytes0 = inputData->mBuffers[0].mDataByteSize;
        if (inputData->mNumberBuffers == 1 && bytes0 == frameCount * sizeof(float) && frameCount <= 4096) {
            if (timestamp && os_unfair_lock_trylock(&gZUSVoiceSessionLock)) {
                gZUSVoiceLastTimestamp = *timestamp;
                gZUSVoiceLastFrameCount = frameCount;
                gZUSVoiceLastChannels = inputData->mBuffers[0].mNumberChannels;
                os_unfair_lock_unlock(&gZUSVoiceSessionLock);
            }
            atomic_store(&gZUSVoiceHasHardwareFrame, YES);

            // Nếu kích hoạt bằng gửi tự động một chạm, hẹn xả nhanh ở nền sau
            // ~250ms kể từ frame trực tiếp đầu tiên, khi phiên
            // VoiceContinuousUploader đã mở.
            if (atomic_load(&gZUSVoiceAutoSendActive)) {
                BOOL expected = NO;
                if (atomic_compare_exchange_strong(&gZUSVoiceAutoStopScheduled, &expected, YES)) {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(250 * NSEC_PER_MSEC)),
                                   dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
                        ZUSVoiceTriggerAutoBurstAndStop(boundGen);
                    });
                }
            }

            float fakeSamples[4096];
            ZUSVoiceFillPCMFloat32(fakeSamples, frameCount, NO);

            AudioBufferList fakeList;
            fakeList.mNumberBuffers = 1;
            fakeList.mBuffers[0].mNumberChannels = inputData->mBuffers[0].mNumberChannels;
            fakeList.mBuffers[0].mDataByteSize = bytes0;
            fakeList.mBuffers[0].mData = fakeSamples;

            return origBlock(timestamp, frameCount, &fakeList);
        }

        return origBlock(timestamp, frameCount, inputData);
    };

    return gZUSVoiceOrigInitReceiverBlock(selfPtr, _cmd, wrappedBlock);
}

static void ZUSVoiceHookMiddleButtonLongPressed(id self, SEL _cmd, id recognizer) {
    if (atomic_load(&gZUSVoiceInjectorArmed) && [recognizer isKindOfClass:[UIGestureRecognizer class]]) {
        UIGestureRecognizerState st = ((UIGestureRecognizer *)recognizer).state;
        if (st == UIGestureRecognizerStateEnded && !atomic_load(&gZUSVoiceSessionFlushed)) {
            // Xả nhanh trên hàng đợi nền trong khi giữ recognizer.state == Ended
            dispatch_semaphore_t sem = dispatch_semaphore_create(0);
            dispatch_async(ZUSVoiceBurstQueue(), ^{
                ZUSVoiceRunBurstFlushOnCurrentThread();
                dispatch_semaphore_signal(sem);
            });
            dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)));
        } else if (st == UIGestureRecognizerStateCancelled || st == UIGestureRecognizerStateFailed) {
            ZUSVoiceFinishVoicePackLifecycle(atomic_load(&gZUSVoiceSessionGeneration));
        }
    }
    if (gZUSVoiceOrigLongPress) {
        gZUSVoiceOrigLongPress(self, _cmd, recognizer);
    }
}

static void ZUSVoiceHookMiddleButtonTapped(id self, SEL _cmd, id recognizer) {
    if (atomic_load(&gZUSVoiceInjectorArmed) && atomic_load(&gZUSVoiceHasHardwareFrame) && !atomic_load(&gZUSVoiceSessionFlushed)) {
        dispatch_async(ZUSVoiceBurstQueue(), ^{
            ZUSVoiceRunBurstFlushOnCurrentThread();
            dispatch_async(dispatch_get_main_queue(), ^{
                if (gZUSVoiceOrigMiddleTap) gZUSVoiceOrigMiddleTap(self, _cmd, recognizer);
            });
        });
        return;
    }
    if (gZUSVoiceOrigMiddleTap) {
        gZUSVoiceOrigMiddleTap(self, _cmd, recognizer);
    }
}

static void ZUSVoiceHookRightButtonTapped(id self, SEL _cmd, id sender) {
    if (atomic_load(&gZUSVoiceInjectorArmed) && atomic_load(&gZUSVoiceHasHardwareFrame) && !atomic_load(&gZUSVoiceSessionFlushed)) {
        dispatch_async(ZUSVoiceBurstQueue(), ^{
            ZUSVoiceRunBurstFlushOnCurrentThread();
            dispatch_async(dispatch_get_main_queue(), ^{
                if (gZUSVoiceOrigRightTap) gZUSVoiceOrigRightTap(self, _cmd, sender);
            });
        });
        return;
    }
    if (gZUSVoiceOrigRightTap) {
        gZUSVoiceOrigRightTap(self, _cmd, sender);
    }
}

static void ZUSVoiceHookForceStopSend(id self, SEL _cmd) {
    if (atomic_load(&gZUSVoiceInjectorArmed) && atomic_load(&gZUSVoiceHasHardwareFrame) && !atomic_load(&gZUSVoiceSessionFlushed)) {
        dispatch_async(ZUSVoiceBurstQueue(), ^{
            ZUSVoiceRunBurstFlushOnCurrentThread();
            dispatch_async(dispatch_get_main_queue(), ^{
                if (gZUSVoiceOrigForceStopSend) gZUSVoiceOrigForceStopSend(self, _cmd);
            });
        });
        return;
    }
    if (gZUSVoiceOrigForceStopSend) {
        gZUSVoiceOrigForceStopSend(self, _cmd);
    }
}

static double ZUSVoiceHookVoiceRecordMinDuration(id self, SEL _cmd) {
    double orig = gZUSVoiceOrigMinDuration ? gZUSVoiceOrigMinDuration(self, _cmd) : 1.0;
    if (atomic_load(&gZUSVoiceInjectorArmed)) {
        return 0.05;
    }
    return orig;
}

static void ZUSVoiceHookUploadDidFinish(id self, SEL _cmd, id uploader, id cfg, id fileLink) {
    if (gZUSVoiceOrigUploadDidFinish) {
        gZUSVoiceOrigUploadDidFinish(self, _cmd, uploader, cfg, fileLink);
    }
    if (atomic_load(&gZUSVoiceSendInProgress)) {
        uint64_t gen = atomic_load(&gZUSVoiceSessionGeneration);
        ZUSVoiceDisarmAudioInjectionOnly();
        // Giữ gZUSVoiceSendInProgress thêm 2 giây để BaseChatTVC addSendingVoice
        // kịp thấy và bỏ qua thời lượng tuỳ chỉnh
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                       dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
            ZUSVoiceFinishVoicePackLifecycle(gen);
        });
    }
}

static void ZUSVoiceHookUploadDidFail(id self, SEL _cmd, id uploader, id cfg, id error) {
    if (gZUSVoiceOrigUploadDidFail) {
        gZUSVoiceOrigUploadDidFail(self, _cmd, uploader, cfg, error);
    }
    if (atomic_load(&gZUSVoiceSendInProgress)) {
        ZUSVoiceFinishVoicePackLifecycle(atomic_load(&gZUSVoiceSessionGeneration));
    }
}

// ============================================================================
// Giải mã âm thanh (ExtAudioFile -> 48kHz Mono Float32)
// ============================================================================

static BOOL ZUSVoiceDecodeFileTo48kFloat32(NSURL *fileURL,
                                           float **samplesOut,
                                           size_t *framesOut,
                                           NSString **errorMessageOut) {
    if (!fileURL.isFileURL || ![[NSFileManager defaultManager] fileExistsAtPath:fileURL.path]) {
        if (errorMessageOut) *errorMessageOut = @"Tệp âm thanh không tồn tại hoặc không truy cập được";
        return NO;
    }

    ExtAudioFileRef extFile = NULL;
    OSStatus status = ExtAudioFileOpenURL((__bridge CFURLRef)fileURL, &extFile);
    if (status != noErr || !extFile) {
        if (errorMessageOut) *errorMessageOut = [NSString stringWithFormat:@"Không mở được tệp âm thanh (%d)", (int)status];
        return NO;
    }

    AudioStreamBasicDescription clientFormat = {0};
    clientFormat.mSampleRate = ZUSVOICE_PCM_TARGET_RATE;
    clientFormat.mFormatID = kAudioFormatLinearPCM;
    clientFormat.mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked | kAudioFormatFlagIsNonInterleaved;
    clientFormat.mBitsPerChannel = 32;
    clientFormat.mChannelsPerFrame = 1;
    clientFormat.mFramesPerPacket = 1;
    clientFormat.mBytesPerFrame = sizeof(float);
    clientFormat.mBytesPerPacket = sizeof(float);

    status = ExtAudioFileSetProperty(extFile,
                                     kExtAudioFileProperty_ClientDataFormat,
                                     sizeof(clientFormat),
                                     &clientFormat);
    if (status != noErr) {
        ExtAudioFileDispose(extFile);
        if (errorMessageOut) *errorMessageOut = [NSString stringWithFormat:@"Cấu hình giải mã âm thanh thất bại (%d)", (int)status];
        return NO;
    }

    const UInt32 chunkFrames = 8192;
    const size_t maxFrames = (size_t)(ZUSVOICE_PCM_TARGET_RATE * ZUSVOICE_PCM_MAX_SECONDS);
    float *chunkBuf = (float *)malloc(chunkFrames * sizeof(float));
    size_t capacity = (size_t)(ZUSVOICE_PCM_TARGET_RATE * 10);
    float *accumBuf = (float *)malloc(capacity * sizeof(float));
    size_t totalFrames = 0;
    BOOL exceededLimit = NO;

    if (!chunkBuf || !accumBuf) {
        if (chunkBuf) free(chunkBuf);
        if (accumBuf) free(accumBuf);
        ExtAudioFileDispose(extFile);
        if (errorMessageOut) *errorMessageOut = @"Không đủ bộ nhớ để giải mã gói thoại";
        return NO;
    }

    while (1) {
        AudioBufferList abl;
        abl.mNumberBuffers = 1;
        abl.mBuffers[0].mNumberChannels = 1;
        abl.mBuffers[0].mDataByteSize = chunkFrames * sizeof(float);
        abl.mBuffers[0].mData = chunkBuf;

        UInt32 numFrames = chunkFrames;
        status = ExtAudioFileRead(extFile, &numFrames, &abl);
        if (status != noErr || numFrames == 0) break;

        if (totalFrames + numFrames > maxFrames) {
            exceededLimit = YES;
            break;
        }

        if (totalFrames + numFrames > capacity) {
            size_t newCap = MAX(capacity * 2, totalFrames + numFrames + (size_t)ZUSVOICE_PCM_TARGET_RATE);
            if (newCap > maxFrames) newCap = maxFrames;
            float *resized = (float *)realloc(accumBuf, newCap * sizeof(float));
            if (!resized) {
                status = -108;
                break;
            }
            accumBuf = resized;
            capacity = newCap;
        }

        memcpy(accumBuf + totalFrames, chunkBuf, numFrames * sizeof(float));
        totalFrames += numFrames;
    }

    free(chunkBuf);
    ExtAudioFileDispose(extFile);

    if (exceededLimit) {
        free(accumBuf);
        if (errorMessageOut) *errorMessageOut = @"Gói thoại vượt quá giới hạn 5 phút, không gửi được";
        return NO;
    }

    if (totalFrames == 0) {
        free(accumBuf);
        if (errorMessageOut) *errorMessageOut = [NSString stringWithFormat:@"Giải mã âm thanh thất bại hoặc nội dung trống (%d)", (int)status];
        return NO;
    }

    *samplesOut = accumBuf;
    *framesOut = totalFrames;
    return YES;
}

// ============================================================================
// Tra ivar an toàn trên ZaloTableViewController (lớp ObjC) cho VoiceBoard
// ============================================================================

static id ZUSVoiceReadObjCIvarObject(id target, const char *ivarName) {
    if (!target || !ivarName) return nil;
    for (Class cls = object_getClass(target); cls && cls != NSObject.class; cls = class_getSuperclass(cls)) {
        Ivar ivar = class_getInstanceVariable(cls, ivarName);
        if (ivar) {
            const char *type = ivar_getTypeEncoding(ivar);
            if (type && type[0] == '@') {
                return object_getIvar(target, ivar);
            }
            return nil;
        }
    }
    return nil;
}

static BOOL ZUSVoiceTryAutoStartRecordingOnMainThread(UIViewController *chatController, uint64_t generation) {
    (void)generation; // bản gốc cũng không dùng tham số này trong thân hàm
    if (!chatController) return NO;

    id viewModel = ZUSVoiceReadObjCIvarObject(chatController, "_voiceBoardViewModel");
    if (!viewModel) {
        SEL setupSel = sel_registerName("setupVoiceBoardView");
        if ([chatController respondsToSelector:setupSel]) {
            ((void (*)(id, SEL))[chatController methodForSelector:setupSel])(chatController, setupSel);
            viewModel = ZUSVoiceReadObjCIvarObject(chatController, "_voiceBoardViewModel");
        }
    }
    if (!viewModel) return NO;

    UIView *boardView = ZUSVoiceReadObjCIvarObject(chatController, "_voiceBoardView");
    SEL startSel = sel_registerName("startRecordFromChatBar");
    if (![viewModel respondsToSelector:startSel]) return NO;

    os_unfair_lock_lock(&gZUSVoiceSessionLock);
    gZUSVoiceAutoViewModel = viewModel;
    gZUSVoiceAutoBoardView = [boardView isKindOfClass:[UIView class]] ? boardView : nil;
    os_unfair_lock_unlock(&gZUSVoiceSessionLock);

    atomic_store(&gZUSVoiceAutoSendActive, YES);
    ((void (*)(id, SEL))[viewModel methodForSelector:startSel])(viewModel, startSel);
    return YES;
}

// ============================================================================
// API công khai của injector
// ============================================================================

@implementation ZUSVoicePCMInjector

+ (BOOL)installHooks {
    Class sinkCls = NSClassFromString(@"AVAudioSinkNode");
    if (sinkCls && !gZUSVoiceSinkHookInstalled) {
        Method m = class_getInstanceMethod(sinkCls, @selector(initWithReceiverBlock:));
        if (m) {
            gZUSVoiceOrigInitReceiverBlock = (ZUSVoiceOrigInitReceiverIMP)method_getImplementation(m);
            method_setImplementation(m, (IMP)ZUSVoiceHookInitWithReceiverBlock);
            gZUSVoiceSinkHookInstalled = (gZUSVoiceOrigInitReceiverBlock != NULL);
        }
    }

    Class engineCls = NSClassFromString(@"AVAudioEngine");
    if (engineCls) {
        if (!gZUSVoiceEngineStartHookInstalled) {
            Method mStart = class_getInstanceMethod(engineCls, @selector(startAndReturnError:));
            if (mStart) {
                gZUSVoiceOrigStartEngine = (ZUSVoiceOrigStartEngineIMP)method_getImplementation(mStart);
                method_setImplementation(mStart, (IMP)ZUSVoiceHookStartEngine);
                gZUSVoiceEngineStartHookInstalled = (gZUSVoiceOrigStartEngine != NULL);
            }
        }
        if (!gZUSVoiceEngineStopHookInstalled) {
            Method mStop = class_getInstanceMethod(engineCls, @selector(stop));
            if (mStop) {
                gZUSVoiceOrigStopEngine = (ZUSVoiceOrigStopEngineIMP)method_getImplementation(mStop);
                method_setImplementation(mStop, (IMP)ZUSVoiceHookStopEngine);
                gZUSVoiceEngineStopHookInstalled = (gZUSVoiceOrigStopEngine != NULL);
            }
        }
    }

    Class boardViewCls = NSClassFromString(@"CommFeatureBusiness.VoiceBoardView");
    if (!boardViewCls) boardViewCls = NSClassFromString(@"_TtC19CommFeatureBusiness14VoiceBoardView");
    if (boardViewCls) {
        if (!gZUSVoiceLongPressHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(boardViewCls, sel_registerName("middleButtonLongPressedWithRecognizer:"));
            if (m) {
                gZUSVoiceOrigLongPress = (ZUSVoiceOrigVoidIdIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookMiddleButtonLongPressed);
                gZUSVoiceLongPressHookInstalled = (gZUSVoiceOrigLongPress != NULL);
            }
        }
        if (!gZUSVoiceMiddleTapHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(boardViewCls, sel_registerName("middleButtonTappedWithRecognizer:"));
            if (m) {
                gZUSVoiceOrigMiddleTap = (ZUSVoiceOrigVoidIdIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookMiddleButtonTapped);
                gZUSVoiceMiddleTapHookInstalled = (gZUSVoiceOrigMiddleTap != NULL);
            }
        }
        if (!gZUSVoiceRightTapHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(boardViewCls, sel_registerName("rightButtonTappedWithSender:"));
            if (m) {
                gZUSVoiceOrigRightTap = (ZUSVoiceOrigVoidIdIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookRightButtonTapped);
                gZUSVoiceRightTapHookInstalled = (gZUSVoiceOrigRightTap != NULL);
            }
        }
    }

    Class vmCls = NSClassFromString(@"CommFeatureBusiness.VoiceBoardViewModel");
    if (!vmCls) vmCls = NSClassFromString(@"_TtC19CommFeatureBusiness19VoiceBoardViewModel");
    if (vmCls) {
        if (!gZUSVoiceForceStopHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(vmCls, sel_registerName("forceStopRecordingByTappingSend"));
            if (m) {
                gZUSVoiceOrigForceStopSend = (ZUSVoiceOrigVoidIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookForceStopSend);
                gZUSVoiceForceStopHookInstalled = (gZUSVoiceOrigForceStopSend != NULL);
            }
        }
        if (!gZUSVoiceUploadFinishHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(vmCls, sel_registerName("uploader:sessionConfiguration:didFinishWithFileLink:"));
            if (m) {
                gZUSVoiceOrigUploadDidFinish = (ZUSVoiceOrigUploadDoneIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookUploadDidFinish);
                gZUSVoiceUploadFinishHookInstalled = (gZUSVoiceOrigUploadDidFinish != NULL);
            }
        }
        if (!gZUSVoiceUploadFailHookInstalled) {
            Method m = ZUSVoiceFindDirectInstanceMethod(vmCls, sel_registerName("uploader:sessionConfiguration:didStopWithError:"));
            if (m) {
                gZUSVoiceOrigUploadDidFail = (ZUSVoiceOrigUploadDoneIMP)method_getImplementation(m);
                method_setImplementation(m, (IMP)ZUSVoiceHookUploadDidFail);
                gZUSVoiceUploadFailHookInstalled = (gZUSVoiceOrigUploadDidFail != NULL);
            }
        }
    }

    Class cfgCls = NSClassFromString(@"CommFeatureBase.ZCFVoiceConfig");
    if (!cfgCls) cfgCls = NSClassFromString(@"_TtC15CommFeatureBase14ZCFVoiceConfig");
    if (cfgCls && !gZUSVoiceMinDurationHookInstalled) {
        Method m = class_getClassMethod(cfgCls, sel_registerName("voiceRecordMinDuration"));
        if (m) {
            gZUSVoiceOrigMinDuration = (ZUSVoiceOrigMinDurationIMP)method_getImplementation(m);
            method_setImplementation(m, (IMP)ZUSVoiceHookVoiceRecordMinDuration);
            gZUSVoiceMinDurationHookInstalled = (gZUSVoiceOrigMinDuration != NULL);
        }
    }

    return gZUSVoiceSinkHookInstalled && gZUSVoiceEngineStartHookInstalled && gZUSVoiceEngineStopHookInstalled;
}

+ (BOOL)isVoicePackSendInProgress {
    return atomic_load(&gZUSVoiceSendInProgress) || atomic_load(&gZUSVoiceInjectorArmed);
}

+ (void)cancelAndReset {
    atomic_fetch_add(&gZUSVoiceSessionGeneration, 1);
    ZUSVoiceFinishVoicePackLifecycle(0);
}

+ (void)prepareAndSendVoicePackAtURL:(NSURL *)fileURL
                      chatController:(UIViewController *)chatController
                          completion:(void (^)(BOOL autoTriggered, NSString * _Nullable errorMessage))completion {
    if (!ZUSModEnabled(ZUSModFeatureVoice)) {
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, @"Kho Giọng đang tắt");
            });
        }
        return;
    }
    [self installHooks];
    if (!gZUSVoiceSinkHookInstalled) {
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, @"Cổng tiêm âm thanh chưa sẵn sàng, hãy khởi động lại Zalo rồi thử lại");
            });
        }
        return;
    }

    __weak UIViewController *weakChat = chatController;
    dispatch_async(ZUSVoiceDecodeQueue(), ^{
        float *samples = NULL;
        size_t totalFrames = 0;
        NSString *errMsg = nil;

        if (!ZUSVoiceDecodeFileTo48kFloat32(fileURL, &samples, &totalFrames, &errMsg)) {
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(NO, errMsg ?: @"Giải mã gói thoại thất bại");
                });
            }
            return;
        }

        uint64_t gen = atomic_fetch_add(&gZUSVoiceSessionGeneration, 1) + 1;

        os_unfair_lock_lock(&gZUSVoicePCMLock);
        if (gZUSVoicePCMBuffer) free(gZUSVoicePCMBuffer);
        gZUSVoicePCMBuffer = samples;
        gZUSVoicePCMTotalFrames = totalFrames;
        gZUSVoicePCMSourceRate = ZUSVOICE_PCM_TARGET_RATE;
        gZUSVoicePCMCursor = 0.0;
        os_unfair_lock_unlock(&gZUSVoicePCMLock);

        atomic_store(&gZUSVoiceHasHardwareFrame, NO);
        atomic_store(&gZUSVoiceBursting, NO);
        atomic_store(&gZUSVoiceSessionFlushed, NO);
        atomic_store(&gZUSVoiceAutoStopScheduled, NO);
        atomic_store(&gZUSVoiceAutoSendActive, NO);
        atomic_store(&gZUSVoiceEngineStoppedAfterFlush, NO);
        atomic_store(&gZUSVoiceSendInProgress, YES);
        atomic_store(&gZUSVoiceInjectorArmed, YES);

        // Hẹn giờ an toàn (120 giây) để một lần gửi thủ công bị bỏ dở không
        // bao giờ giữ tiêm micro mãi
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(120 * NSEC_PER_SEC)),
                       dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
            if (atomic_load(&gZUSVoiceSessionGeneration) == gen && atomic_load(&gZUSVoiceInjectorArmed)) {
                ZUSVoiceFinishVoicePackLifecycle(gen);
            }
        });

        dispatch_async(dispatch_get_main_queue(), ^{
            UIViewController *strongChat = weakChat;
            BOOL started = ZUSVoiceTryAutoStartRecordingOnMainThread(strongChat, gen);
            if (!started) {
                if (completion) completion(NO, nil);
                return;
            }

            // Xác nhận AVAudioSinkNode thật sự sống dậy trong 1,5 giây;
            // nếu không (ví dụ hộp thoại quyền micro hoặc trạng thái bận),
            // nhẹ nhàng lùi về nhấn ngắn thủ công.
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1500 * NSEC_PER_MSEC)),
                           dispatch_get_main_queue(), ^{
                if (atomic_load(&gZUSVoiceSessionGeneration) != gen) return;
                BOOL alive = atomic_load(&gZUSVoiceHasHardwareFrame) || atomic_load(&gZUSVoiceSessionFlushed);
                if (!alive) {
                    atomic_store(&gZUSVoiceAutoSendActive, NO);
                }
                if (completion) completion(alive, nil);
            });
        });
    });
}

@end

// ============================================================================
// Phần 2 — Kho Giọng: thư viện gói thoại, ô menu "+", thời lượng tuỳ chỉnh
// ============================================================================

// ----- Tuỳ chọn thời lượng tuỳ chỉnh (qua kho prefs của ZUS) -----
// Lưu một từ điển {mode: 0=Thật/1=Tuỳ chỉnh, seconds: số giây} dưới
// khoá "voiceCustomDuration" của cầu nối ZUSModPref/ZUSModSetPref.
static NSDictionary *ZUSVoiceDurationPref(void) {
    id value = ZUSModPref(@"voiceCustomDuration");
    return [value isKindOfClass:NSDictionary.class] ? (NSDictionary *)value : @{};
}

static BOOL ZUSVoiceCustomDurationEnabled(void) {
    return [ZUSVoiceDurationPref()[@"mode"] integerValue] == 1;
}

static double ZUSVoiceCustomDurationRawSeconds(void) {
    return [ZUSVoiceDurationPref()[@"seconds"] doubleValue];
}

static double ZUSVoiceCustomDurationSeconds(void) {
    double seconds = ZUSVoiceCustomDurationRawSeconds();
    return seconds > 0 ? seconds : 5.0;
}

static void ZUSVoiceSetCustomDurationMode(BOOL custom) {
    NSMutableDictionary *pref = [ZUSVoiceDurationPref() mutableCopy];
    pref[@"mode"] = @(custom ? 1 : 0);
    ZUSModSetPref(@"voiceCustomDuration", pref);
}

static void ZUSVoiceSetCustomDurationSeconds(double seconds) {
    NSMutableDictionary *pref = [ZUSVoiceDurationPref() mutableCopy];
    pref[@"seconds"] = @(seconds);
    ZUSModSetPref(@"voiceCustomDuration", pref);
}

static NSString *ZUSVoiceLibraryPath(void) {
    NSURL *base = [[[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory
                                                          inDomains:NSUserDomainMask] firstObject];
    NSURL *folder = [base URLByAppendingPathComponent:@"ZUS/VoicePacks" isDirectory:YES];
    [[NSFileManager defaultManager] createDirectoryAtURL:folder
                             withIntermediateDirectories:YES
                                              attributes:nil
                                                   error:nil];
    return folder.path;
}

static uint16_t ZUSVoiceZip16(const uint8_t *p) {
    return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t ZUSVoiceZip32(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static BOOL ZUSVoiceSafeZipEntryName(NSString *name) {
    if (!name.length || [name hasPrefix:@"/"] || [name containsString:@"\\"]) return NO;
    for (NSString *part in [name componentsSeparatedByString:@"/"]) {
        if ([part isEqualToString:@".."] || [part isEqualToString:@"."]) return NO;
    }
    return YES;
}

static BOOL ZUSVoiceExtractZip(NSURL *zipURL, NSString *folder, NSUInteger *importedCount, NSError **outError) {
    NSData *archive = [NSData dataWithContentsOfURL:zipURL options:NSDataReadingMappedIfSafe error:outError];
    if (!archive || archive.length < 22) return NO;
    const uint8_t *bytes = archive.bytes;
    NSUInteger searchStart = archive.length > 65557 ? archive.length - 65557 : 0;
    NSInteger eocd = -1;
    for (NSInteger i = (NSInteger)archive.length - 22; i >= (NSInteger)searchStart; i--) {
        if ((NSUInteger)i + 22 <= archive.length && ZUSVoiceZip32(bytes + i) == 0x06054b50) {
            eocd = i;
            break;
        }
    }
    if (eocd < 0) {
        if (outError) *outError = [NSError errorWithDomain:@"ZUSVoiceZIP" code:1 userInfo:@{NSLocalizedDescriptionKey:@"Mục lục ZIP bị hỏng hoặc định dạng không được hỗ trợ"}];
        return NO;
    }
    uint16_t disk = ZUSVoiceZip16(bytes + eocd + 4);
    uint16_t centralDisk = ZUSVoiceZip16(bytes + eocd + 6);
    uint16_t entriesOnDisk = ZUSVoiceZip16(bytes + eocd + 8);
    uint16_t entries = ZUSVoiceZip16(bytes + eocd + 10);
    uint32_t centralSize = ZUSVoiceZip32(bytes + eocd + 12);
    uint32_t centralOffset = ZUSVoiceZip32(bytes + eocd + 16);
    if (disk != 0 || centralDisk != 0 || entriesOnDisk != entries ||
        (uint64_t)centralOffset + centralSize > (uint64_t)eocd) {
        if (outError) *outError = [NSError errorWithDomain:@"ZUSVoiceZIP" code:2 userInfo:@{NSLocalizedDescriptionKey:@"Không hỗ trợ gói ZIP chia phần hoặc ZIP64"}];
        return NO;
    }

    NSSet *allowed = [NSSet setWithArray:@[@"mp3",@"m4a",@"wav",@"caf",@"aac",@"aif",@"aiff"]];
    NSUInteger imported = 0;
    uint64_t totalOutput = 0;
    uint32_t cursor = centralOffset;
    for (uint16_t index = 0; index < entries; index++) {
        if ((uint64_t)cursor + 46 > archive.length || ZUSVoiceZip32(bytes + cursor) != 0x02014b50) break;
        const uint8_t *central = bytes + cursor;
        uint16_t flags = ZUSVoiceZip16(central + 8);
        uint16_t method = ZUSVoiceZip16(central + 10);
        uint32_t expectedCRC = ZUSVoiceZip32(central + 16);
        uint32_t compressedSize = ZUSVoiceZip32(central + 20);
        uint32_t uncompressedSize = ZUSVoiceZip32(central + 24);
        uint16_t nameLength = ZUSVoiceZip16(central + 28);
        uint16_t extraLength = ZUSVoiceZip16(central + 30);
        uint16_t commentLength = ZUSVoiceZip16(central + 32);
        uint32_t localOffset = ZUSVoiceZip32(central + 42);
        uint64_t next = (uint64_t)cursor + 46 + nameLength + extraLength + commentLength;
        if (next > archive.length) break;
        NSString *entryName = [[NSString alloc] initWithBytes:central + 46 length:nameLength encoding:NSUTF8StringEncoding];
        cursor = (uint32_t)next;

        if (!ZUSVoiceSafeZipEntryName(entryName) || [entryName hasSuffix:@"/"] ||
            (flags & 1) || (method != 0 && method != 8)) continue;
        NSString *extension = entryName.pathExtension.lowercaseString;
        if (![allowed containsObject:extension] || uncompressedSize == 0 ||
            uncompressedSize > 64U * 1024U * 1024U ||
            totalOutput + uncompressedSize > 256ULL * 1024ULL * 1024ULL) continue;

        if ((uint64_t)localOffset + 30 > archive.length ||
            ZUSVoiceZip32(bytes + localOffset) != 0x04034b50) continue;
        const uint8_t *local = bytes + localOffset;
        uint16_t localFlags = ZUSVoiceZip16(local + 6);
        uint16_t localMethod = ZUSVoiceZip16(local + 8);
        uint16_t localNameLength = ZUSVoiceZip16(local + 26);
        uint16_t localExtraLength = ZUSVoiceZip16(local + 28);
        uint64_t dataOffset = (uint64_t)localOffset + 30 + localNameLength + localExtraLength;
        if (localFlags != flags || localMethod != method ||
            dataOffset + compressedSize > archive.length) continue;

        NSMutableData *output = [NSMutableData dataWithLength:uncompressedSize];
        if (method == 0) {
            if (compressedSize != uncompressedSize) continue;
            memcpy(output.mutableBytes, bytes + dataOffset, uncompressedSize);
        } else {
            z_stream stream = {0};
            stream.next_in = (Bytef *)(bytes + dataOffset);
            stream.avail_in = compressedSize;
            stream.next_out = (Bytef *)output.mutableBytes;
            stream.avail_out = uncompressedSize;
            if (inflateInit2(&stream, -MAX_WBITS) != Z_OK) continue;
            int status = inflate(&stream, Z_FINISH);
            BOOL valid = status == Z_STREAM_END && stream.total_out == uncompressedSize;
            inflateEnd(&stream);
            if (!valid) continue;
        }
        uLong crc = crc32(0L, Z_NULL, 0);
        crc = crc32(crc, (const Bytef *)output.bytes, (uInt)output.length);
        if ((uint32_t)crc != expectedCRC) continue;

        NSString *baseName = entryName.lastPathComponent;
        NSString *destination = [folder stringByAppendingPathComponent:baseName];
        if ([NSFileManager.defaultManager fileExistsAtPath:destination]) {
            destination = [folder stringByAppendingPathComponent:
                [NSString stringWithFormat:@"%@-%@.%@", baseName.stringByDeletingPathExtension, NSUUID.UUID.UUIDString, extension]];
        }
        if ([output writeToFile:destination options:NSDataWritingAtomic error:nil]) {
            imported++;
            totalOutput += uncompressedSize;
        }
    }
    if (importedCount) *importedCount = imported;
    if (!imported) {
        if (outError) *outError = [NSError errorWithDomain:@"ZUSVoiceZIP" code:3 userInfo:@{NSLocalizedDescriptionKey:@"Trong gói nén không có âm thanh dùng được, hoặc định dạng/phương thức nén không được hỗ trợ"}];
        return NO;
    }
    return YES;
}

static void ZUSVoiceOpenPicker(UIViewController *presentingViewController);

static IMP ZUSVoiceOriginalCreateAttachMediaView;
static IMP ZUSVoiceOriginalGridLayoutSubviews;
static IMP ZUSVoiceOriginalCellLayoutSubviews;
static BOOL ZUSVoiceGridLayoutHookInstalled;
static BOOL ZUSVoiceCellLayoutHookInstalled;
static const NSInteger ZUSVoiceEntryTileTag = 0x5A56504B;
static const void *ZUSVoiceEntryTargetKey = &ZUSVoiceEntryTargetKey;

static BOOL ZUSVoiceClassMatchesShortName(Class cls, NSString *shortName) {
    if (!cls || !shortName.length) return NO;
    NSString *suffix = [@"." stringByAppendingString:shortName];
    for (Class current = cls; current; current = class_getSuperclass(current)) {
        NSString *name = NSStringFromClass(current);
        if ([name isEqualToString:shortName] || [name hasSuffix:suffix]) return YES;
    }
    return NO;
}

static Class ZUSVoiceResolveClassByShortName(NSString *shortName) {
    if (!shortName.length) return Nil;
    Class cls = NSClassFromString(shortName);
    if (!cls) cls = objc_getClass(shortName.UTF8String);
    if (cls) return cls;

    // 1.4.26 (vá chống lag theo bài học 1.4.21): so khớp bằng
    // chuỗi C thuần — bản gốc cấp phát một NSString cho TỪNG
    // class trong danh sách (hàng chục nghìn class) ở mỗi lần
    // dò; ở đây chỉ strcmp trên tên thô, không cấp phát.
    const char *want = shortName.UTF8String;
    if (!want) return Nil;
    size_t wantLen = strlen(want);
    int capacity = objc_getClassList(NULL, 0);
    if (capacity <= 0) return Nil;
    Class *classes = (Class *)calloc((size_t)capacity, sizeof(Class));
    if (!classes) return Nil;
    int count = objc_getClassList(classes, capacity);
    Class match = Nil;
    for (int i = 0; i < count; i++) {
        const char *rawName = class_getName(classes[i]);
        if (!rawName) continue;
        size_t rawLen = strlen(rawName);
        if (rawLen == wantLen && strcmp(rawName, want) == 0) {
            match = classes[i];
            break;
        }
        if (rawLen > wantLen && rawName[rawLen - wantLen - 1] == '.' &&
            strcmp(rawName + (rawLen - wantLen), want) == 0) {
            match = classes[i];
            break;
        }
    }
    free(classes);
    return match;
}

static Method ZUSVoiceFindDirectMethod(Class cls, SEL selector) {
    if (!cls || !selector) return NULL;
    unsigned int count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    Method found = NULL;
    for (unsigned int i = 0; i < count; i++) {
        if (method_getName(methods[i]) == selector) {
            found = methods[i];
            break;
        }
    }
    free(methods);
    return found;
}

static BOOL ZUSVoiceInstallLayoutHook(Class targetClass, IMP replacement, IMP *original) {
    if (!targetClass || !replacement || !original) return NO;
    if (*original) return YES;

    SEL selector = @selector(layoutSubviews);
    Method direct = ZUSVoiceFindDirectMethod(targetClass, selector);
    if (direct) {
        *original = method_setImplementation(direct, replacement);
        return (*original != NULL);
    }

    Method inherited = class_getInstanceMethod(targetClass, selector);
    if (!inherited) return NO;

    IMP inheritedIMP = method_getImplementation(inherited);
    const char *types = method_getTypeEncoding(inherited);
    if (class_addMethod(targetClass, selector, replacement, types)) {
        *original = inheritedIMP;
        return YES;
    }

    direct = ZUSVoiceFindDirectMethod(targetClass, selector);
    if (direct) {
        *original = method_setImplementation(direct, replacement);
        return (*original != NULL);
    }
    return NO;
}

static UIViewController *ZUSVoiceContainingViewController(UIView *view) {
    UIResponder *responder = view;
    while (responder) {
        if ([responder isKindOfClass:UIViewController.class]) return (UIViewController *)responder;
        responder = responder.nextResponder;
    }
    return nil;
}

static UIViewController *ZUSVoiceTopViewControllerForWindow(UIWindow *window) {
    if (!window) return nil;
    UIViewController *top = window.rootViewController;
    for (NSUInteger depth = 0; top && depth < 20; depth++) {
        if (top.presentedViewController) {
            top = top.presentedViewController;
            continue;
        }
        if ([top isKindOfClass:UINavigationController.class]) {
            UIViewController *visible = ((UINavigationController *)top).visibleViewController;
            if (visible && visible != top) { top = visible; continue; }
        }
        if ([top isKindOfClass:UITabBarController.class]) {
            UIViewController *selected = ((UITabBarController *)top).selectedViewController;
            if (selected && selected != top) { top = selected; continue; }
        }
        break;
    }
    return top;
}

@interface ZUSVoicePackEntryTarget : NSObject
@property (nonatomic, weak) UIView *entryView;
- (void)openVoicePacks;
@end

@implementation ZUSVoicePackEntryTarget
- (void)openVoicePacks {
    if (!ZUSModEnabled(ZUSModFeatureVoice)) return;
    UIView *entry = self.entryView;
    UIViewController *presenter = ZUSVoiceContainingViewController(entry);
    if (!presenter) presenter = ZUSVoiceTopViewControllerForWindow(entry.window);
    if (!presenter) return;
    if (presenter.presentedViewController) {
        UIViewController *top = ZUSVoiceTopViewControllerForWindow(entry.window);
        if (top) presenter = top;
    }
    ZUSVoiceOpenPicker(presenter);
}
@end

@interface ZUSVoiceEntryTileView : UIControl
@property (nonatomic, strong) UIView *circleView;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleView;
@end

@implementation ZUSVoiceEntryTileView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.clipsToBounds = NO;
        self.userInteractionEnabled = YES;

        _circleView = [[UIView alloc] initWithFrame:CGRectZero];
        _circleView.backgroundColor = [UIColor colorWithRed:0.05 green:0.47 blue:0.93 alpha:1.0];
        _circleView.userInteractionEnabled = NO;
        [self addSubview:_circleView];

        _iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"waveform"]];
        if (!_iconView.image) _iconView.image = [UIImage systemImageNamed:@"mic.fill"];
        _iconView.tintColor = UIColor.whiteColor;
        _iconView.contentMode = UIViewContentModeScaleAspectFit;
        _iconView.userInteractionEnabled = NO;
        [_circleView addSubview:_iconView];

        _titleView = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleView.text = @"Kho Giọng";
        _titleView.textAlignment = NSTextAlignmentCenter;
        _titleView.font = [UIFont systemFontOfSize:13.0];
        _titleView.textColor = UIColor.labelColor;
        _titleView.userInteractionEnabled = NO;
        [self addSubview:_titleView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = CGRectGetWidth(self.bounds);
    CGFloat height = CGRectGetHeight(self.bounds);
    CGFloat circle = MIN(54.0, width * 0.58);
    CGFloat top = MAX(4.0, (height - circle - 22.0) * 0.5);
    _circleView.frame = CGRectMake((width - circle) * 0.5, top, circle, circle);
    _circleView.layer.cornerRadius = circle * 0.5;
    CGFloat icon = circle * 0.48;
    _iconView.frame = CGRectMake((circle - icon) * 0.5, (circle - icon) * 0.5, icon, icon);
    _titleView.frame = CGRectMake(1.0, CGRectGetMaxY(_circleView.frame) + 5.0, width - 2.0, 18.0);
}
@end

static UIView *ZUSVoiceFindAnchorCellInGrid(UICollectionView *grid) {
    if (![grid isKindOfClass:UICollectionView.class]) return nil;
    NSArray<UICollectionViewCell *> *visible = grid.visibleCells;
    UICollectionViewCell *bestCell = nil;
    NSInteger maxItem = -1;

    for (UICollectionViewCell *cell in visible) {
        if (cell.tag == ZUSVoiceEntryTileTag || cell.hidden || cell.alpha < 0.01) continue;
        NSIndexPath *indexPath = [grid indexPathForCell:cell];
        if (!indexPath) continue;
        if (indexPath.section == 0 && indexPath.item == 10) return cell;
        if (indexPath.item > maxItem) {
            maxItem = indexPath.item;
            bestCell = cell;
        }
    }
    if (bestCell) return bestCell;

    UIView *geometricBest = nil;
    CGFloat bestY = -CGFLOAT_MAX;
    CGFloat bestX = -CGFLOAT_MAX;
    for (UIView *candidate in grid.subviews) {
        if (candidate.tag == ZUSVoiceEntryTileTag || candidate.hidden || candidate.alpha < 0.01) continue;
        BOOL isCandidate = [candidate isKindOfClass:UICollectionViewCell.class] ||
                           ZUSVoiceClassMatchesShortName(candidate.class, @"InputFunctionCell");
        if (!isCandidate || CGRectGetWidth(candidate.bounds) < 40.0 ||
            CGRectGetHeight(candidate.bounds) < 40.0) continue;
        CGFloat y = CGRectGetMinY(candidate.frame);
        CGFloat x = CGRectGetMinX(candidate.frame);
        if (y > bestY + 1.0 || (fabs(y - bestY) <= 1.0 && x > bestX)) {
            bestY = y;
            bestX = x;
            geometricBest = candidate;
        }
    }
    return geometricBest;
}

static void ZUSVoiceInjectOrUpdateVoiceEntryInGrid(UICollectionView *grid) {
    if (![grid isKindOfClass:UICollectionView.class]) return;
    if (!NSThread.isMainThread) {
        __weak UICollectionView *weakGrid = grid;
        dispatch_async(dispatch_get_main_queue(), ^{
            ZUSVoiceInjectOrUpdateVoiceEntryInGrid(weakGrid);
        });
        return;
    }

    // Công tắc tổng: ô "Kho Giọng" chỉ được thêm vào menu "+" khi
    // tính năng đang bật — kiểm tra ngay tại lúc menu được dựng;
    // đang tắt thì ẩn ô đã chèn (nếu có) và dừng tại đây.
    if (!ZUSModEnabled(ZUSModFeatureVoice)) {
        UIView *existing = [grid viewWithTag:ZUSVoiceEntryTileTag];
        if (existing) existing.hidden = YES;
        return;
    }

    if (CGRectGetWidth(grid.bounds) < 200.0 || CGRectGetHeight(grid.bounds) < 80.0) return;

    UIView *anchorCell = ZUSVoiceFindAnchorCellInGrid(grid);
    if (!anchorCell) return;

    CGRect cellFrame = anchorCell.frame;
    CGFloat cellWidth = CGRectGetWidth(cellFrame);
    CGFloat cellHeight = CGRectGetHeight(cellFrame);
    CGFloat targetX = CGRectGetMaxX(cellFrame);
    CGFloat availableWidth = CGRectGetMaxX(grid.bounds) - targetX;
    if (cellWidth < 40.0 || cellHeight < 40.0 || availableWidth < cellWidth * 0.65 ||
        CGRectGetMinY(cellFrame) < -cellHeight || CGRectGetMinY(cellFrame) > CGRectGetHeight(grid.bounds)) {
        return;
    }

    CGRect targetFrame = CGRectMake(targetX, CGRectGetMinY(cellFrame),
                                    MIN(cellWidth, availableWidth), cellHeight);

    ZUSVoiceEntryTileView *tile = (ZUSVoiceEntryTileView *)[grid viewWithTag:ZUSVoiceEntryTileTag];
    if (![tile isKindOfClass:ZUSVoiceEntryTileView.class]) {
        tile = [[ZUSVoiceEntryTileView alloc] initWithFrame:targetFrame];
        tile.tag = ZUSVoiceEntryTileTag;
        ZUSVoicePackEntryTarget *target = [ZUSVoicePackEntryTarget new];
        target.entryView = tile;
        [tile addTarget:target action:@selector(openVoicePacks) forControlEvents:UIControlEventTouchUpInside];
        objc_setAssociatedObject(tile, ZUSVoiceEntryTargetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [grid addSubview:tile];
    } else {
        tile.frame = targetFrame;
    }

    tile.hidden = NO;
    tile.alpha = 1.0;
    tile.userInteractionEnabled = YES;
    [grid bringSubviewToFront:tile];
}

static void ZUSVoiceAttachmentGridLayoutSubviews(id self, SEL cmd) {
    if (ZUSVoiceOriginalGridLayoutSubviews) {
        ((void (*)(id, SEL))ZUSVoiceOriginalGridLayoutSubviews)(self, cmd);
    }
    ZUSVoiceInjectOrUpdateVoiceEntryInGrid((UICollectionView *)self);
}

static void ZUSVoiceAttachmentCellLayoutSubviews(id self, SEL cmd) {
    if (ZUSVoiceOriginalCellLayoutSubviews) {
        ((void (*)(id, SEL))ZUSVoiceOriginalCellLayoutSubviews)(self, cmd);
    }
    UIView *parent = ((UIView *)self).superview;
    while (parent && !ZUSVoiceClassMatchesShortName(parent.class, @"InputFunctionCollectionView")) {
        parent = parent.superview;
    }
    if ([parent isKindOfClass:UICollectionView.class]) {
        ZUSVoiceInjectOrUpdateVoiceEntryInGrid((UICollectionView *)parent);
    }
}

static void ZUSVoiceInjectVoicePackEntry(id controller) {
    if (![controller isKindOfClass:UIViewController.class]) return;
    UIView *root = ((UIViewController *)controller).view;
    if (!root) return;
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:root];
    while (stack.count) {
        UIView *view = stack.lastObject;
        [stack removeLastObject];
        if (ZUSVoiceClassMatchesShortName(view.class, @"InputFunctionCollectionView") &&
            [view isKindOfClass:UICollectionView.class]) {
            ZUSVoiceInjectOrUpdateVoiceEntryInGrid((UICollectionView *)view);
        }
        for (UIView *child in view.subviews) {
            if (!child.hidden && child.alpha > 0.01) [stack addObject:child];
        }
    }
}

static void ZUSVoiceCreateAttachMediaView(id self, SEL cmd) {
    if (ZUSVoiceOriginalCreateAttachMediaView) {
        ((void (*)(id, SEL))ZUSVoiceOriginalCreateAttachMediaView)(self, cmd);
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        ZUSVoiceInjectVoicePackEntry(self);
    });
}

// ============================================================================
// Tìm controller chat đang hoạt động (để tự kích hoạt VoiceBoardViewModel)
// ============================================================================

static UIViewController *ZUSVoiceFindVoiceSenderInControllerTree(UIViewController *controller,
                                                                   SEL selector,
                                                                   NSHashTable<UIViewController *> *visited) {
    if (!controller || [visited containsObject:controller]) return nil;
    [visited addObject:controller];

    if ([controller respondsToSelector:selector]) return controller;

    UIViewController *found = ZUSVoiceFindVoiceSenderInControllerTree(controller.presentingViewController, selector, visited);
    if (found) return found;
    found = ZUSVoiceFindVoiceSenderInControllerTree(controller.parentViewController, selector, visited);
    if (found) return found;

    if ([controller isKindOfClass:UINavigationController.class]) {
        for (UIViewController *child in ((UINavigationController *)controller).viewControllers) {
            found = ZUSVoiceFindVoiceSenderInControllerTree(child, selector, visited);
            if (found) return found;
        }
    }
    if ([controller isKindOfClass:UITabBarController.class]) {
        for (UIViewController *child in ((UITabBarController *)controller).viewControllers) {
            found = ZUSVoiceFindVoiceSenderInControllerTree(child, selector, visited);
            if (found) return found;
        }
    }
    if ([controller isKindOfClass:UISplitViewController.class]) {
        for (UIViewController *child in ((UISplitViewController *)controller).viewControllers) {
            found = ZUSVoiceFindVoiceSenderInControllerTree(child, selector, visited);
            if (found) return found;
        }
    }
    for (UIViewController *child in controller.childViewControllers) {
        found = ZUSVoiceFindVoiceSenderInControllerTree(child, selector, visited);
        if (found) return found;
    }
    return ZUSVoiceFindVoiceSenderInControllerTree(controller.presentedViewController, selector, visited);
}

static UIViewController *ZUSVoiceResolveActiveChatController(UIViewController *preferredController) {
    SEL selector = sel_registerName("addSendingVoiceWithAudioItem:fileLink:uploading:source:");
    NSHashTable<UIViewController *> *visited =
        [NSHashTable hashTableWithOptions:NSPointerFunctionsObjectPointerPersonality];

    UIViewController *sender = ZUSVoiceFindVoiceSenderInControllerTree(preferredController, selector, visited);
    if (sender) return sender;

    NSMutableArray<UIWindow *> *windows = [NSMutableArray array];
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.activationState != UISceneActivationStateForegroundActive &&
                windowScene.activationState != UISceneActivationStateForegroundInactive) continue;
            for (UIWindow *window in windowScene.windows) {
                if (!window.hidden && window.alpha > 0.01) [windows addObject:window];
            }
        }
    }

    [windows sortUsingComparator:^NSComparisonResult(UIWindow *a, UIWindow *b) {
        if (a.isKeyWindow == b.isKeyWindow) return NSOrderedSame;
        return a.isKeyWindow ? NSOrderedAscending : NSOrderedDescending;
    }];

    for (UIWindow *window in windows) {
        sender = ZUSVoiceFindVoiceSenderInControllerTree(window.rootViewController, selector, visited);
        if (sender) return sender;
    }
    return nil;
}

// ============================================================================
// Móc thời lượng gửi đi tuỳ chỉnh (bỏ qua nghiêm ngặt trong lúc gửi gói thoại)
// ============================================================================

static const void *ZUSVoiceCustomDurationAssociationKey = &ZUSVoiceCustomDurationAssociationKey;
static IMP ZUSVoiceOriginalAudioItemDuration;
static IMP ZUSVoiceOriginalAddSendingVoice;
static BOOL ZUSVoiceRuntimeHooksStarted;
static BOOL ZUSVoiceDurationHookInstalled;
static BOOL ZUSVoiceAddVoiceHookInstalled;
static BOOL ZUSVoiceCreateAttachHookInstalled;

static NSString *ZUSVoiceFormatDuration(NSTimeInterval duration) {
    NSInteger seconds = MAX(0, (NSInteger)llround(duration));
    return [NSString stringWithFormat:@"%ld:%02ld", (long)(seconds / 60), (long)(seconds % 60)];
}

static double ZUSVoiceAudioItemDuration(id self, SEL cmd) {
    if (!ZUSModEnabled(ZUSModFeatureVoice)) {
        return ZUSVoiceOriginalAudioItemDuration ? ((double (*)(id, SEL))ZUSVoiceOriginalAudioItemDuration)(self, cmd) : 0.0;
    }
    NSNumber *custom = objc_getAssociatedObject(self, ZUSVoiceCustomDurationAssociationKey);
    if (custom) return custom.doubleValue;
    return ZUSVoiceOriginalAudioItemDuration ? ((double (*)(id, SEL))ZUSVoiceOriginalAudioItemDuration)(self, cmd) : 0.0;
}

static void ZUSVoiceAddSendingVoice(id self, SEL cmd, id audioItem, id fileLink,
                                    BOOL uploading, long long source) {
    if (ZUSModEnabled(ZUSModFeatureVoice)) {
        if (ZUSVoiceCustomDurationEnabled() && audioItem) {
            double seconds = ZUSVoiceCustomDurationRawSeconds();
            if (seconds <= 0) seconds = 5.0;
            seconds = MIN(seconds, 3600.0);
            objc_setAssociatedObject(audioItem, ZUSVoiceCustomDurationAssociationKey, @(seconds),
                                     OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        } else if (audioItem) {
            objc_setAssociatedObject(audioItem, ZUSVoiceCustomDurationAssociationKey, nil,
                                     OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }

    if (ZUSVoiceOriginalAddSendingVoice) {
        ((void (*)(id, SEL, id, id, BOOL, long long))ZUSVoiceOriginalAddSendingVoice)
            (self, cmd, audioItem, fileLink, uploading, source);
    }
}

static void ZUSVoiceHookDirectMethod(Class cls, SEL selector, IMP replacement, IMP *original) {
    if (!cls || !selector || !original) return;
    Method found = ZUSVoiceFindDirectMethod(cls, selector);
    if (!found) return;
    *original = method_setImplementation(found, replacement);
}

static BOOL ZUSVoiceInstallRuntimeHooksOnce(void) {
    BOOL pcmReady = [ZUSVoicePCMInjector installHooks];

    Class audioItem = NSClassFromString(@"CommFeatureBase.AudioItem");
    if (!audioItem) audioItem = NSClassFromString(@"_TtC15CommFeatureBase9AudioItem");
    Class baseChat = NSClassFromString(@"BaseChatTVC");
    Class gridClass = ZUSVoiceResolveClassByShortName(@"InputFunctionCollectionView");
    Class cellClass = ZUSVoiceResolveClassByShortName(@"InputFunctionCell");

    if (gridClass && !ZUSVoiceGridLayoutHookInstalled) {
        ZUSVoiceGridLayoutHookInstalled = ZUSVoiceInstallLayoutHook(gridClass, (IMP)ZUSVoiceAttachmentGridLayoutSubviews, &ZUSVoiceOriginalGridLayoutSubviews);
    }
    if (cellClass && !ZUSVoiceCellLayoutHookInstalled) {
        ZUSVoiceCellLayoutHookInstalled = ZUSVoiceInstallLayoutHook(cellClass, (IMP)ZUSVoiceAttachmentCellLayoutSubviews, &ZUSVoiceOriginalCellLayoutSubviews);
    }
    if (audioItem && !ZUSVoiceDurationHookInstalled) {
        ZUSVoiceHookDirectMethod(audioItem, sel_registerName("duration"), (IMP)ZUSVoiceAudioItemDuration, &ZUSVoiceOriginalAudioItemDuration);
        ZUSVoiceDurationHookInstalled = (ZUSVoiceOriginalAudioItemDuration != NULL);
    }
    if (baseChat && !ZUSVoiceAddVoiceHookInstalled) {
        ZUSVoiceHookDirectMethod(baseChat,
                                 sel_registerName("addSendingVoiceWithAudioItem:fileLink:uploading:source:"),
                                 (IMP)ZUSVoiceAddSendingVoice, &ZUSVoiceOriginalAddSendingVoice);
        ZUSVoiceAddVoiceHookInstalled = (ZUSVoiceOriginalAddSendingVoice != NULL);
    }
    if (baseChat && !ZUSVoiceCreateAttachHookInstalled) {
        ZUSVoiceHookDirectMethod(baseChat, sel_registerName("createAttachMediaView"),
                                 (IMP)ZUSVoiceCreateAttachMediaView, &ZUSVoiceOriginalCreateAttachMediaView);
        ZUSVoiceCreateAttachHookInstalled = (ZUSVoiceOriginalCreateAttachMediaView != NULL);
    }

    return (pcmReady &&
            ZUSVoiceGridLayoutHookInstalled &&
            ZUSVoiceAddVoiceHookInstalled &&
            ZUSVoiceDurationHookInstalled);
}

// 1.4.26 (vá chống lag theo bài học 1.4.21): bản gốc hẹn giờ
// trên MAIN queue mỗi 1 giây và thử lại VÔ HẠN tới khi mọi móc
// đều gắn xong — nếu Zalo đổi tên một class, vòng này quét
// danh sách class trên main queue mãi mãi làm máy lag. Bản ZUS:
// chạy ở queue nền tiện ích, trần 20 lần thử (~20 giây) rồi
// dừng hẳn và ghi log; móc nào đã gắn được vẫn giữ nguyên.
static void ZUSVoiceScheduleRuntimeHookAttempt(NSUInteger attempt) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)NSEC_PER_SEC),
                   dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        @autoreleasepool {
            // 1.4.28: KHÔNG xét công tắc ở tầng lắp nữa (xem
            // ZUSVoiceInstall) — chuỗi thử phải chạy hết để móc
            // luôn sẵn; từng sự kiện tự xét công tắc.
            if (ZUSVoiceInstallRuntimeHooksOnce()) {
                ZUSModLog(@"Kho Giọng: đã gắn xong các móc runtime sau %lu lần thử", (unsigned long)(attempt + 1));
            } else if (attempt + 1 >= 20) {
                ZUSModLog(@"Kho Giọng: dừng thử gắn móc runtime sau 20 lần (có class chưa xuất hiện — xem các dòng gắn móc ở trên)");
            } else {
                ZUSVoiceScheduleRuntimeHookAttempt(attempt + 1);
            }
        }
    });
}

void ZUSVoiceInstall(void) {
    // 1.4.28: lắp VÔ ĐIỀU KIỆN như 3 module còn lại. Bản
    // 1.4.26/27 trả về ngay khi công tắc tắt tại thời điểm
    // lắp — mà hàm này chỉ được gọi lúc Zalo vừa mở, khi
    // khoá mới còn mặc định tắt, nên toàn bộ móc không bao
    // giờ được lắp (log 2026-12-03 18:14: module không có
    // nổi một dòng). Công tắc chỉ xét theo từng sự kiện
    // (ô menu +, tiêm PCM, thời lượng) như thiết kế gốc.
    @synchronized ([NSObject class]) {
        if (ZUSVoiceRuntimeHooksStarted) return;
        ZUSVoiceRuntimeHooksStarted = YES;
    }
    ZUSModLog(@"Kho Giọng: lắp module (công tắc hiện tại=%d) — móc lắp sẵn vô điều kiện, công tắc xét theo từng sự kiện", (int)ZUSModEnabled(ZUSModFeatureVoice));
    BOOL pcmReady = [ZUSVoicePCMInjector installHooks];
    ZUSModLog(@"Kho Giọng: gắn móc injector PCM — %@", pcmReady ? @"xong" : @"chưa đủ (sẽ thử lại cùng các móc runtime)");
    ZUSVoiceScheduleRuntimeHookAttempt(0);
}

// ============================================================================
// Giao diện chọn gói thoại & quản lý Kho Giọng
// ============================================================================

@interface ZUSVoiceSettingsController : UITableViewController <UIDocumentPickerDelegate, AVAudioPlayerDelegate>
- (instancetype)initForVoiceSelectionFromController:(UIViewController *)controller;
@end

@implementation ZUSVoiceSettingsController {
    NSArray<NSURL *> *_audioFiles;
    AVAudioPlayer *_player;
    NSURL *_playingURL;
    __weak UIViewController *_voiceSendController;
    BOOL _selectionMode;
}

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (instancetype)initForVoiceSelectionFromController:(UIViewController *)controller {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _voiceSendController = controller;
        _selectionMode = YES;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Kho Giọng";
    self.tableView.rowHeight = 58.0;
    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Đóng"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(close)];
    [self reloadAudioFiles];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reloadAudioFiles];
}

- (void)close {
    [_player stop];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)reloadAudioFiles {
    NSArray<NSURL *> *urls = [[NSFileManager defaultManager]
        contentsOfDirectoryAtURL:[NSURL fileURLWithPath:ZUSVoiceLibraryPath() isDirectory:YES]
        includingPropertiesForKeys:@[NSURLNameKey, NSURLIsRegularFileKey]
        options:NSDirectoryEnumerationSkipsHiddenFiles
        error:nil];
    NSMutableArray *valid = [NSMutableArray array];
    NSSet *extensions = [NSSet setWithArray:@[@"mp3", @"m4a", @"wav", @"caf", @"aac", @"aif", @"aiff"]];
    for (NSURL *url in urls) {
        if ([extensions containsObject:url.pathExtension.lowercaseString]) [valid addObject:url];
    }
    _audioFiles = [valid sortedArrayUsingComparator:^NSComparisonResult(NSURL *a, NSURL *b) {
        return [a.lastPathComponent localizedCaseInsensitiveCompare:b.lastPathComponent];
    }];
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 2 : _audioFiles.count + 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"Thời lượng tin thoại" : @"Gói thoại của tôi";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) return @"Chế độ Thật giữ nguyên thời lượng thực tế; chế độ Tuỳ chỉnh thay đổi thời lượng hiển thị của tin thoại gửi đi (gồm cả gói thoại và ghi âm thường), nội dung âm thanh không đổi.";
    return @"Hỗ trợ nhập từng tệp âm thanh hoặc nhập hàng loạt từ gói ZIP. Định dạng: MP3, M4A, WAV, CAF, AAC, AIFF.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *reuse = @"ZUSVoiceCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:reuse];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:reuse];
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.detailTextLabel.text = nil;
    cell.imageView.image = nil;
    cell.textLabel.textColor = UIColor.labelColor;

    if (indexPath.section == 0 && indexPath.row == 0) {
        cell.textLabel.text = @"Chế độ thời lượng";
        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Thật", @"Tuỳ chỉnh"]];
        seg.selectedSegmentIndex = ZUSVoiceCustomDurationEnabled() ? 1 : 0;
        [seg addTarget:self action:@selector(modeChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = seg;
    } else if (indexPath.section == 0) {
        cell.textLabel.text = @"Thời lượng tuỳ chỉnh";
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%.2f giây", ZUSVoiceCustomDurationSeconds()];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else if (indexPath.row == 0) {
        cell.textLabel.text = @"Nhập gói thoại";
        cell.detailTextLabel.text = @"Chọn tệp âm thanh hoặc gói ZIP để nhập hàng loạt";
        cell.imageView.image = [UIImage systemImageNamed:@"plus.circle"];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else {
        NSURL *url = _audioFiles[indexPath.row - 1];
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
        NSTimeInterval duration = CMTimeGetSeconds(asset.duration);
        cell.textLabel.text = url.URLByDeletingPathExtension.lastPathComponent;
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ · %@", ZUSVoiceFormatDuration(duration), url.pathExtension.uppercaseString];
        cell.imageView.image = [UIImage systemImageNamed:@"waveform"];
        cell.accessoryType = UITableViewCellAccessoryNone;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
        cell.accessoryView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"play.circle"]];
        cell.accessoryView.frame = CGRectMake(0, 0, 28, 28);
    }
    return cell;
}

- (void)modeChanged:(UISegmentedControl *)sender {
    ZUSVoiceSetCustomDurationMode(sender.selectedSegmentIndex == 1);
}

- (void)chooseDuration {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Thời lượng tin thoại tuỳ chỉnh"
                                                                   message:@"Nhập thời lượng mong muốn (giây), hỗ trợ số thập phân, trong khoảng 0.1–3600 giây"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = @"Ví dụ: 1.5 hoặc 8";
        field.keyboardType = UIKeyboardTypeDecimalPad;
        double current = ZUSVoiceCustomDurationRawSeconds();
        field.text = current > 0 ? [NSString stringWithFormat:@"%.2f", current] : @"5";
        field.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Lưu" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        NSString *raw = alert.textFields.firstObject.text ?: @"";
        NSScanner *scanner = [NSScanner scannerWithString:[raw stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]];
        double seconds = 0;
        BOOL valid = [scanner scanDouble:&seconds] && scanner.isAtEnd && isfinite(seconds) && seconds >= 0.1 && seconds <= 3600.0;
        if (!valid) {
            UIAlertController *error = [UIAlertController alertControllerWithTitle:@"Thời lượng không hợp lệ"
                                                                           message:@"Hãy nhập một số trong khoảng 0.1 đến 3600."
                                                                    preferredStyle:UIAlertControllerStyleAlert];
            [error addAction:[UIAlertAction actionWithTitle:@"Nhập lại" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *a) { [self chooseDuration]; }]];
            [self presentViewController:error animated:YES completion:nil];
            return;
        }
        ZUSVoiceSetCustomDurationSeconds(seconds);
        [self.tableView reloadData];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)importAudio {
    UTType *zipType = [UTType typeWithFilenameExtension:@"zip"];
    if (!zipType) zipType = [UTType typeWithIdentifier:@"public.data"];
    UIDocumentPickerViewController *picker =
        [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeAudio, zipType] asCopy:YES];
    picker.delegate = self;
    picker.allowsMultipleSelection = YES;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSFileManager *fm = NSFileManager.defaultManager;
    NSString *folder = ZUSVoiceLibraryPath();
    NSUInteger zipImported = 0;
    NSMutableArray<NSString *> *errors = [NSMutableArray array];
    for (NSURL *url in urls) {
        NSString *ext = url.pathExtension.lowercaseString;
        if ([ext isEqualToString:@"zip"]) {
            NSError *zipError = nil;
            NSUInteger count = 0;
            if (ZUSVoiceExtractZip(url, folder, &count, &zipError)) zipImported += count;
            else if (zipError.localizedDescription.length) [errors addObject:zipError.localizedDescription];
            continue;
        }
        if (![@[@"mp3", @"m4a", @"wav", @"caf", @"aac", @"aif", @"aiff"] containsObject:ext]) continue;
        NSString *base = url.lastPathComponent.stringByDeletingPathExtension;
        NSString *destination = [folder stringByAppendingPathComponent:url.lastPathComponent];
        if ([fm fileExistsAtPath:destination]) {
            destination = [folder stringByAppendingPathComponent:
                [NSString stringWithFormat:@"%@-%@.%@", base, NSUUID.UUID.UUIDString, ext]];
        }
        NSError *error = nil;
        if (![fm copyItemAtURL:url toURL:[NSURL fileURLWithPath:destination] error:&error]) {
            ZUSModLog(@"Kho Giọng: nhập tệp thất bại: %@", error);
        }
    }
    [self reloadAudioFiles];
    if (zipImported > 0 || errors.count > 0) {
        NSString *message = zipImported > 0 ? [NSString stringWithFormat:@"Đã nhập %lu tệp âm thanh từ ZIP.", (unsigned long)zipImported] : @"Chưa nhập được tệp âm thanh nào.";
        if (errors.count) message = [message stringByAppendingFormat:@"\n%@", [errors componentsJoinedByString:@"\n"]];
        UIAlertController *result = [UIAlertController alertControllerWithTitle:@"Kết quả nhập gói thoại" message:message preferredStyle:UIAlertControllerStyleAlert];
        [result addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:result animated:YES completion:nil];
    }
}

- (void)playAudioAtURL:(NSURL *)url {
    if ([_playingURL isEqual:url] && _player.isPlaying) {
        [_player stop];
        _player = nil;
        _playingURL = nil;
        return;
    }
    [_player stop];
    NSError *error = nil;
    _player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
    if (!_player || error) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Không phát được"
                                                                       message:error.localizedDescription ?: @"Định dạng âm thanh không được hỗ trợ"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    _player.delegate = self;
    [_player prepareToPlay];
    [_player play];
    _playingURL = url;
}

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    _playingURL = nil;
}

- (void)sendSelectedVoicePackAtURL:(NSURL *)url {
    [_player stop];
    _player = nil;
    _playingURL = nil;

    UIViewController *chatVC = ZUSVoiceResolveActiveChatController(_voiceSendController);
    if (!chatVC) {
        UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Gửi thất bại"
                                                                     message:@"Không tìm thấy cửa sổ chat hiện tại — hãy mở Kho Giọng ngay trong trang chat"
                                                              preferredStyle:UIAlertControllerStyleAlert];
        [err addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:err animated:YES completion:nil];
        return;
    }

    __weak UIViewController *weakChat = chatVC;
    [self dismissViewControllerAnimated:YES completion:^{
        UIViewController *strongChat = weakChat;
        [ZUSVoicePCMInjector prepareAndSendVoicePackAtURL:url chatController:strongChat completion:^(BOOL autoTriggered, NSString * _Nullable errorMessage) {
            UIViewController *presenter = weakChat;
            if (!presenter || presenter.presentedViewController) return;

            if (errorMessage.length) {
                UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Gửi gói thoại thất bại"
                                                                             message:errorMessage
                                                                      preferredStyle:UIAlertControllerStyleAlert];
                [err addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                [presenter presentViewController:err animated:YES completion:nil];
            } else if (!autoTriggered) {
                UIAlertController *tip = [UIAlertController alertControllerWithTitle:@"Gói thoại đã sẵn sàng"
                                                                             message:@"Không tự khởi động được ghi âm. Hãy nhấn nút ghi âm gốc khoảng 1 giây rồi thả ra — gói thoại sẽ được gửi trọn ngay lập tức."
                                                                      preferredStyle:UIAlertControllerStyleAlert];
                [tip addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                [presenter presentViewController:tip animated:YES completion:nil];
            }
        }];
    }];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) {
        if (indexPath.row == 1) [self chooseDuration];
        return;
    }
    if (indexPath.row == 0) {
        [self importAudio];
    } else {
        NSURL *url = _audioFiles[indexPath.row - 1];
        if (!_selectionMode) {
            [self playAudioAtURL:url];
            return;
        }
        UIAlertController *actions = [UIAlertController alertControllerWithTitle:url.lastPathComponent
                                                                         message:@"Chọn thao tác"
                                                                  preferredStyle:UIAlertControllerStyleActionSheet];
        [actions addAction:[UIAlertAction actionWithTitle:@"Gửi tin thoại" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            [self sendSelectedVoicePackAtURL:url];
        }]];
        [actions addAction:[UIAlertAction actionWithTitle:@"Nghe thử" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            [self playAudioAtURL:url];
        }]];
        [actions addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
        actions.popoverPresentationController.sourceView = self.tableView;
        actions.popoverPresentationController.sourceRect = [self.tableView rectForRowAtIndexPath:indexPath];
        [self presentViewController:actions animated:YES completion:nil];
    }
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.section == 1 && indexPath.row > 0;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (style != UITableViewCellEditingStyleDelete || indexPath.section != 1 || indexPath.row == 0) return;
    NSURL *url = _audioFiles[indexPath.row - 1];
    if ([_playingURL isEqual:url]) { [_player stop]; _player = nil; _playingURL = nil; }
    [NSFileManager.defaultManager removeItemAtURL:url error:nil];
    [self reloadAudioFiles];
}

@end

static void ZUSVoicePresentController(UIViewController *rootController, UIViewController *presentingViewController) {
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:rootController];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    if (@available(iOS 15.0, *)) {
        nav.sheetPresentationController.detents = @[UISheetPresentationControllerDetent.largeDetent];
        nav.sheetPresentationController.prefersGrabberVisible = YES;
    }
    [presentingViewController presentViewController:nav animated:YES completion:nil];
}

void ZUSVoiceOpenManager(UIViewController *presenter) {
    if (!presenter) return;
    if (!ZUSModEnabled(ZUSModFeatureVoice)) return;
    ZUSVoicePresentController([ZUSVoiceSettingsController new], presenter);
}

static void ZUSVoiceOpenPicker(UIViewController *presentingViewController) {
    if (!presentingViewController || presentingViewController.presentedViewController) return;
    if (!ZUSModEnabled(ZUSModFeatureVoice)) return;
    ZUSVoiceSettingsController *controller =
        [[ZUSVoiceSettingsController alloc] initForVoiceSelectionFromController:presentingViewController];
    ZUSVoicePresentController(controller, presentingViewController);
}
