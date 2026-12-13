#import <UIKit/UIKit.h>

@interface BGHelper : NSObject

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

+ (instancetype)sharedInstance;
- (BOOL)hasCustomBackground;
- (UIImage *)currentBackgroundImage;
- (void)applyBackgroundToChatView:(UIView *)containerView;
- (void)applyBackgroundToInboxView:(UIView *)containerView;
- (void)styleChatBubblesInView:(UIView *)rootView;
- (void)applyLiquidGlassToBarView:(UIView *)barView isStory:(BOOL)isStory;
- (void)applyLiquidGlassToBottomTabBar:(UIView *)tabBarView;
- (void)applyLiquidGlassNavIfAvailable:(UIViewController *)vc;
- (NSString *)dumpPrivacyCandidates;
- (void)showSettingsMenu;
- (void)showStartupToast;

@end