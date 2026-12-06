// ZUSModBridge.h — cầu nối cho các module gộp ở 1.4.26
// (Kho Giọng / Anonymous / AI tự trả lời, port từ ZolaRK).
// Các hàm ZUSMod* do Tweak.x cài đặt; các hàm ZUSVoice*/
// ZUSAnon*/ZUSAIR* do từng file module cài đặt. Mọi module
// đều thuần runtime (không Substrate), tự kiểm tra tồn tại
// class/method trước khi móc, và thoát sớm ngay khi công tắc
// của tính năng đang tắt (giữ Zalo mượt — cam kết với anh).
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, ZUSModFeature) {
    ZUSModFeatureRewrite = 0,   // chống thu hồi viết-lại (trong Tweak.x)
    ZUSModFeatureVoice   = 1,   // Kho Giọng
    ZUSModFeatureAnon    = 2,   // Anonymous
    ZUSModFeatureAI      = 3,   // AI tự trả lời
};

// Đọc công tắc tính năng từ biến RAM đã nạp sẵn (O(1), an
// toàn gọi trong đường nóng) — Tweak.x cài đặt.
BOOL ZUSModEnabled(ZUSModFeature feature);

// Ghi log vào ZUS.log (đi qua đúng đường ZUSLog) — Tweak.x
// cài đặt.
void ZUSModLog(NSString *format, ...);

// Đọc/ghi một giá trị trong kho prefs của ZUS (dùng cho các
// tuỳ chọn nhỏ của module cần sống cùng hồ sơ ZUS) —
// Tweak.x cài đặt.
id _Nullable ZUSModPref(NSString *key);
void ZUSModSetPref(NSString *key, id _Nullable value);

// ----- Kho Giọng (ZUSVoice.m) -----
void ZUSVoiceInstall(void);
void ZUSVoiceOpenManager(UIViewController *presenter);

// ----- Anonymous (ZUSAnon.m) -----
void ZUSAnonInstall(void);
void ZUSAnonClearAll(void);

// ----- AI tự trả lời (ZUSAIR.m) -----
void ZUSAIRInstall(void);
void ZUSAIRPresentConfig(UIViewController *presenter);

NS_ASSUME_NONNULL_END
