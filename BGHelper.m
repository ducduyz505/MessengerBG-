
#import "BGHelper.h"
#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>

static NSInteger const kBGChatBgTag      = 998870;
static NSInteger const kBGInboxBgTag     = 998880;
static NSInteger const kBGDimOverlayTag  = 998885;

static NSString * const kBGImageFileName = @"messenger_bg_custom.jpg";

static NSString * const kBGKeyShowInbox     = @"BG_ShowOnInboxEnabled";
static NSString * const kBGKeyTransSticker  = @"BG_TransparentStickerInputEnabled";
static NSString * const kBGKeyStyledBubbles = @"BG_StyledChatBubblesEnabled";
static NSString * const kBGKeyBubbleAlpha   = @"BG_BubbleAlpha";
static NSString * const kBGKeySharpness     = @"BG_BackgroundSharpness";
static NSString * const kBGKeyDimness       = @"BG_BackgroundDimness";

static NSString * const kBGKeyAntiViewOnce = @"BG_AntiViewOnceEnabled";
static NSString * const kBGKeyAntiUnsend   = @"BG_AntiUnsendEnabled";
static NSString * const kBGKeyLiquidGlass  = @"BG_LiquidGlassNavEnabled";
static NSString * const kBGKeyNoTyping     = @"BG_DisableTypingEnabled";
static NSString * const kBGKeyAntiSeen     = @"BG_AntiSeenEnabled";

static NSString * const kBGFacebookURL =
@"https://www.facebook.com/share/1DmXbA9zfS/?mibextid=wwXIfr";

static NSString * const kBGTikTokURL =
@"https://www.tiktok.com/@qicute1st?_t=ZS-9CBUqlKdOV8";

#pragma mark - PREMIUM BLACK DESIGN SYSTEM

static UIColor *BGBlack(void) {
    return [UIColor colorWithRed:0.025 green:0.025 blue:0.035 alpha:1.0];
}

static UIColor *BGCard(void) {
    return [UIColor colorWithRed:0.075 green:0.075 blue:0.09 alpha:1.0];
}

static UIColor *BGCardSecondary(void) {
    return [UIColor colorWithWhite:0.13 alpha:1.0];
}

static UIColor *BGAccent(void) {
    return [UIColor colorWithWhite:0.90 alpha:1.0];
}

static UIColor *BGMuted(void) {
    return [UIColor colorWithWhite:0.58 alpha:1.0];
}

static UIColor *BGBorder(void) {
    return [UIColor colorWithWhite:1.0 alpha:0.10];
}

static UILabel *BGCreateLabel(NSString *text,
                              CGFloat size,
                              UIFontWeight weight,
                              UIColor *color) {
    UILabel *label = [[UILabel alloc] init];
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    label.numberOfLines = 0;
    return label;
}

static void BGStyleCard(UIView *view) {
    view.backgroundColor = BGCard();
    view.layer.cornerRadius = 18.0;
    view.layer.borderWidth = 1.0;
    view.layer.borderColor = BGBorder().CGColor;
    view.clipsToBounds = YES;
}

@implementation BGHelper {
    UIImage *_cachedBGImage;
}

#pragma mark - Singleton

+ (instancetype)sharedInstance {
    static BGHelper *instance = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });

    return instance;
}

#pragma mark - Preferences

- (BOOL)bgBoolForKey:(NSString *)key defaultValue:(BOOL)defVal {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];

    return [ud objectForKey:key]
        ? [ud boolForKey:key]
        : defVal;
}

- (void)bgSetBool:(BOOL)value forKey:(NSString *)key {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];

    [ud setBool:value forKey:key];
    [ud synchronize];
}

- (instancetype)init {
    self = [super init];

    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];

        _showOnInboxEnabled =
            [self bgBoolForKey:kBGKeyShowInbox defaultValue:NO];

        _transparentStickerAndInputEnabled =
            [self bgBoolForKey:kBGKeyTransSticker defaultValue:YES];

        _styledChatBubblesEnabled =
            [self bgBoolForKey:kBGKeyStyledBubbles defaultValue:YES];

        _bubbleAlpha =
            [ud objectForKey:kBGKeyBubbleAlpha]
            ? [ud floatForKey:kBGKeyBubbleAlpha] : 0.82f;

        _backgroundSharpness =
            [ud objectForKey:kBGKeySharpness]
            ? [ud floatForKey:kBGKeySharpness] : 1.0f;

        _backgroundDimness =
            [ud objectForKey:kBGKeyDimness]
            ? [ud floatForKey:kBGKeyDimness] : 0.0f;

        _antiViewOnceEnabled =
            [self bgBoolForKey:kBGKeyAntiViewOnce defaultValue:YES];

        _antiUnsendEnabled =
            [self bgBoolForKey:kBGKeyAntiUnsend defaultValue:YES];

        _liquidGlassNavEnabled =
            [self bgBoolForKey:kBGKeyLiquidGlass defaultValue:NO];

        _disableTypingIndicatorEnabled =
            [self bgBoolForKey:kBGKeyNoTyping defaultValue:YES];

        _antiSeenEnabled =
            [self bgBoolForKey:kBGKeyAntiSeen defaultValue:NO];

        [self reloadBackgroundImage];
    }

    return self;
}

#pragma mark - Setters

- (void)setShowOnInboxEnabled:(BOOL)value {
    _showOnInboxEnabled = value;
    [self bgSetBool:value forKey:kBGKeyShowInbox];
}

- (void)setTransparentStickerAndInputEnabled:(BOOL)value {
    _transparentStickerAndInputEnabled = value;
    [self bgSetBool:value forKey:kBGKeyTransSticker];
}

- (void)setStyledChatBubblesEnabled:(BOOL)value {
    _styledChatBubblesEnabled = value;
    [self bgSetBool:value forKey:kBGKeyStyledBubbles];
}

- (void)setBubbleAlpha:(CGFloat)value {
    _bubbleAlpha = MAX(0.35f, MIN(1.0f, value));

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setFloat:(float)_bubbleAlpha forKey:kBGKeyBubbleAlpha];
    [ud synchronize];
}

- (void)setBackgroundSharpness:(CGFloat)value {
    _backgroundSharpness = MAX(0.0f, MIN(1.0f, value));

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setFloat:(float)_backgroundSharpness forKey:kBGKeySharpness];
    [ud synchronize];
}

- (void)setBackgroundDimness:(CGFloat)value {
    _backgroundDimness = MAX(0.0f, MIN(0.85f, value));

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setFloat:(float)_backgroundDimness forKey:kBGKeyDimness];
    [ud synchronize];
}

- (void)setAntiViewOnceEnabled:(BOOL)value {
    _antiViewOnceEnabled = value;
    [self bgSetBool:value forKey:kBGKeyAntiViewOnce];
}

- (void)setAntiUnsendEnabled:(BOOL)value {
    _antiUnsendEnabled = value;
    [self bgSetBool:value forKey:kBGKeyAntiUnsend];
}

- (void)setLiquidGlassNavEnabled:(BOOL)value {
    _liquidGlassNavEnabled = value;
    [self bgSetBool:value forKey:kBGKeyLiquidGlass];
}

- (void)setDisableTypingIndicatorEnabled:(BOOL)value {
    _disableTypingIndicatorEnabled = value;
    [self bgSetBool:value forKey:kBGKeyNoTyping];
}

- (void)setAntiSeenEnabled:(BOOL)value {
    _antiSeenEnabled = value;
    [self bgSetBool:value forKey:kBGKeyAntiSeen];
}

#pragma mark - Background Storage

- (NSString *)backgroundFilePath {
    NSArray *paths =
        NSSearchPathForDirectoriesInDomains(
            NSDocumentDirectory,
            NSUserDomainMask,
            YES
        );

    NSString *docDir = paths.firstObject ?: NSTemporaryDirectory();

    return [docDir stringByAppendingPathComponent:kBGImageFileName];
}

- (void)reloadBackgroundImage {
    NSString *path = [self backgroundFilePath];

    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        _cachedBGImage = [UIImage imageWithContentsOfFile:path];
    } else {
        _cachedBGImage = nil;
    }
}

- (BOOL)hasCustomBackground {
    return _cachedBGImage != nil;
}

- (UIImage *)currentBackgroundImage {
    return _cachedBGImage;
}

- (void)saveBackgroundImage:(UIImage *)image {
    if (!image) return;

    NSData *data = UIImageJPEGRepresentation(image, 0.92f);
    if (!data) return;

    [data writeToFile:[self backgroundFilePath] atomically:YES];

    _cachedBGImage = [UIImage imageWithData:data];
}

- (void)clearBackgroundImage {
    NSString *path = [self backgroundFilePath];

    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    }

    _cachedBGImage = nil;
}

#pragma mark - Background Rendering

- (void)applyImage:(UIImage *)image
       toContainer:(UIView *)containerView
           withTag:(NSInteger)tag {

    if (!containerView || !image) return;

    UIImageView *bgView =
        (UIImageView *)[containerView viewWithTag:tag];

    if (!bgView) {
        bgView = [[UIImageView alloc] initWithFrame:containerView.bounds];

        bgView.tag = tag;
        bgView.autoresizingMask =
            UIViewAutoresizingFlexibleWidth |
            UIViewAutoresizingFlexibleHeight;

        bgView.contentMode = UIViewContentModeScaleAspectFill;
        bgView.clipsToBounds = YES;
        bgView.userInteractionEnabled = NO;

        [containerView insertSubview:bgView atIndex:0];
    } else {
        bgView.frame = containerView.bounds;

        if (containerView.subviews.firstObject != bgView) {
            [containerView sendSubviewToBack:bgView];
        }
    }

    bgView.image = image;
    bgView.alpha = 0.65f + (0.35f * _backgroundSharpness);

    UIView *dimView = [bgView viewWithTag:kBGDimOverlayTag];

    if (!dimView) {
        dimView = [[UIView alloc] initWithFrame:bgView.bounds];

        dimView.tag = kBGDimOverlayTag;
        dimView.autoresizingMask =
            UIViewAutoresizingFlexibleWidth |
            UIViewAutoresizingFlexibleHeight;

        dimView.userInteractionEnabled = NO;

        [bgView addSubview:dimView];
    } else {
        dimView.frame = bgView.bounds;
    }

    dimView.backgroundColor =
        [UIColor colorWithWhite:0.0 alpha:_backgroundDimness];
}

- (void)applyBackgroundToChatView:(UIView *)containerView {
    if (![self hasCustomBackground]) {
        [[containerView viewWithTag:kBGChatBgTag] removeFromSuperview];
        return;
    }

    [self applyImage:_cachedBGImage
         toContainer:containerView
             withTag:kBGChatBgTag];
}

- (void)applyBackgroundToInboxView:(UIView *)containerView {
    if (![self hasCustomBackground] || !_showOnInboxEnabled) {
        [[containerView viewWithTag:kBGInboxBgTag] removeFromSuperview];
        return;
    }

    [self applyImage:_cachedBGImage
         toContainer:containerView
             withTag:kBGInboxBgTag];
}

#pragma mark - Chat Bubble Styling

- (void)styleChatBubblesInView:(UIView *)rootView {
    if (!_styledChatBubblesEnabled || !rootView) return;

    for (UIView *sub in rootView.subviews) {
        CGFloat w = sub.bounds.size.width;
        CGFloat h = sub.bounds.size.height;

        BOOL looksLikeBubble =
            (w >= 44 &&
             w <= rootView.bounds.size.width * 0.82 &&
             h >= 28 &&
             h <= 420);

        if (looksLikeBubble &&
            sub.backgroundColor &&
            ![sub.backgroundColor isEqual:[UIColor clearColor]]) {

            CGFloat r = 0, g = 0, b = 0, a = 0;

            if ([sub.backgroundColor getRed:&r
                                      green:&g
                                       blue:&b
                                      alpha:&a] && a > 0.05f) {

                sub.backgroundColor =
                    [UIColor colorWithRed:r
                                   green:g
                                    blue:b
                                   alpha:_bubbleAlpha];

                sub.opaque = NO;
            }
        }

        [self styleChatBubblesInView:sub];
    }
}

#pragma mark - Liquid Glass

- (void)applyLiquidGlassToBottomTabBar:(UIView *)tabBarView {
    (void)tabBarView;
}

- (void)applyLiquidGlassToBarView:(UIView *)barView isStory:(BOOL)isStory {
    (void)barView;
    (void)isStory;
}

- (void)applyLiquidGlassNavIfAvailable:(UIViewController *)vc {
    (void)vc;
}
