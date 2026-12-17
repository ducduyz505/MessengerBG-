
#import <UIKit/UIKit.h>

@interface BGHelper : NSObject
<UIImagePickerControllerDelegate, UINavigationControllerDelegate>

#pragma mark - Settings

@property (nonatomic, assign) BOOL showOnInboxEnabled;
@property (nonatomic, assign) BOOL transparentStickerAndInputEnabled;
@property (nonatomic, assign) BOOL styledChatBubblesEnabled;

@property (nonatomic, assign) CGFloat bubbleAlpha;
@property (nonatomic, assign) CGFloat backgroundSharpness;
@property (nonatomic, assign) CGFloat backgroundDimness;

@property (nonatomic, assign) BOOL antiViewOnceEnabled;
@property (nonatomic, assign) BOOL antiUnsendEnabled;
@property (nonatomic, assign) BOOL liquidGlassNavEnabled;
@property (nonatomic, assign) BOOL disableTypingIndicatorEnabled;
@property (nonatomic, assign) BOOL antiSeenEnabled;

#pragma mark - Singleton

+ (instancetype)sharedInstance;

#pragma mark - Background

- (BOOL)hasCustomBackground;
- (UIImage *)currentBackgroundImage;

- (void)saveBackgroundImage:(UIImage *)image;
- (void)clearBackgroundImage;
- (void)reloadBackgroundImage;

- (void)applyBackgroundToChatView:(UIView *)containerView;
- (void)applyBackgroundToInboxView:(UIView *)containerView;

#pragma mark - Chat Styling

- (void)styleChatBubblesInView:(UIView *)rootView;

#pragma mark - Liquid Glass

- (void)applyLiquidGlassToBarView:(UIView *)barView
                          isStory:(BOOL)isStory;

- (void)applyLiquidGlassToBottomTabBar:(UIView *)tabBarView;

- (void)applyLiquidGlassNavIfAvailable:(UIViewController *)vc;

#pragma mark - Image Picker

- (void)presentImagePickerFrom:(UIViewController *)presenter;

#pragma mark - Diagnostics

- (NSString *)dumpPrivacyCandidates;

#pragma mark - Interface

- (void)showSettingsMenu;
- (void)showStartupToast;

@end
