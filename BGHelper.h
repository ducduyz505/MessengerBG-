#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>

@interface BGHelper : NSObject <PHPickerViewControllerDelegate>

+ (instancetype)sharedInstance;
- (void)showStartupToast;
- (void)showSettingsMenu;
- (void)applyBackgroundToChatView:(UIView *)chatContainer;
- (void)applyBackgroundToInboxView:(UIView *)inboxContainer;
- (void)refreshAllBackgrounds;
- (BOOL)hasCustomBackground;
- (BOOL)showOnInboxEnabled;

@end