#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>

@interface BGHelper : NSObject <PHPickerViewControllerDelegate>

+ (instancetype)sharedInstance;
- (void)showSettingsMenu;
- (void)applyBackgroundToWindow:(UIWindow *)window;
- (BOOL)hasCustomBackground;
- (BOOL)isOpaqueSystemOrBWColor:(UIColor *)color;

@end