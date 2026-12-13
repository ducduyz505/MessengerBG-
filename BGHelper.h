#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>

NS_ASSUME_NONNULL_BEGIN

@interface BGHelper : NSObject <PHPickerViewControllerDelegate>

+ (instancetype)sharedInstance;

// Đường dẫn file & thư mục chuẩn
- (NSString *)documentsDirectory;
- (NSString *)pathInDocuments:(NSString *)fileName;
- (NSString *)pathInSubfolder:(NSString *)folderName fileName:(NSString *)fileName;
- (NSString *)savedImagePath;

// Cấu hình
- (BOOL)hasCustomBackground;
- (BOOL)showOnInboxEnabled;
- (BOOL)clearStickerTrayEnabled;
- (BOOL)showStartupToastEnabled;
- (CGFloat)dimAlpha;
- (CGFloat)clarityValue;
- (CGFloat)blurAlpha;
- (NSString *)qualityDescriptionForClarity:(CGFloat)clarity;

// Hiển thị & xử lý giao diện
- (void)showStartupToast;
- (void)dismissStartupToast;
- (void)applyBackgroundToChatView:(UIView *)chatContainer;
- (void)applyBackgroundToInboxView:(UIView *)inboxContainer;
- (void)applyTransparentStickerTrayInView:(UIView *)root;
- (void)fixChatBubblesInView:(UIView *)root;
- (void)refreshAllBackgrounds;
- (void)resetAllSettings;

// Mở menu Messenger BG Plus
- (void)showSettingsMenu;

@end

NS_ASSUME_NONNULL_END