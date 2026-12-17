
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

#pragma mark - Image Picker

- (UIViewController *)bgTopViewController {
    UIWindow *window = nil;

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;

            UIWindowScene *windowScene = (UIWindowScene *)scene;

            for (UIWindow *candidate in windowScene.windows) {
                if (candidate.isKeyWindow) {
                    window = candidate;
                    break;
                }
            }

            if (window) break;
        }
    }

    if (!window) return nil;

    UIViewController *vc = window.rootViewController;

    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }

    return vc;
}

- (void)presentImagePickerFrom:(UIViewController *)presenter {
    if (!presenter) return;

    if (![UIImagePickerController isSourceTypeAvailable:
          UIImagePickerControllerSourceTypePhotoLibrary]) {
        return;
    }

    UIImagePickerController *picker =
        [[UIImagePickerController alloc] init];

    picker.sourceType =
        UIImagePickerControllerSourceTypePhotoLibrary;

    picker.delegate = (id)self;
    picker.allowsEditing = YES;

    [presenter presentViewController:picker
                            animated:YES
                          completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker
didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {

    UIImage *image =
        info[UIImagePickerControllerEditedImage];

    if (!image) {
        image = info[UIImagePickerControllerOriginalImage];
    }

    if (image) {
        [self saveBackgroundImage:image];
    }

    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Privacy Diagnostic

- (NSString *)dumpPrivacyCandidates {
    NSMutableString *output = [NSMutableString string];

    unsigned int count = 0;
    Class *classes = objc_copyClassList(&count);

    [output appendString:@"Messenger Runtime Classes\n\n"];

    for (unsigned int i = 0; i < count; i++) {
        NSString *name = NSStringFromClass(classes[i]);

        if ([name localizedCaseInsensitiveContainsString:@"message"] ||
            [name localizedCaseInsensitiveContainsString:@"thread"] ||
            [name localizedCaseInsensitiveContainsString:@"chat"]) {
            [output appendFormat:@"%@\n", name];
        }
    }

    free(classes);

    return output;
}

#pragma mark - Premium Black Settings

- (void)showSettingsMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *presenter = [self bgTopViewController];

        if (!presenter) return;

        UIAlertController *menu =
        [UIAlertController
            alertControllerWithTitle:@"Messenger BG Plus"
            message:@"PREMIUM BLACK\nDeveloped by Đức Duy"
            preferredStyle:UIAlertControllerStyleActionSheet];

        [menu addAction:[UIAlertAction
            actionWithTitle:@"Chọn ảnh nền"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                [self presentImagePickerFrom:presenter];
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:self.showOnInboxEnabled
                ? @"Tắt nền Inbox" : @"Bật nền Inbox"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                self.showOnInboxEnabled = !self.showOnInboxEnabled;
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:self.transparentStickerAndInputEnabled
                ? @"Tắt trong suốt Sticker/Input"
                : @"Bật trong suốt Sticker/Input"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                self.transparentStickerAndInputEnabled =
                    !self.transparentStickerAndInputEnabled;
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:self.styledChatBubblesEnabled
                ? @"Tắt tùy chỉnh bong bóng"
                : @"Bật tùy chỉnh bong bóng"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                self.styledChatBubblesEnabled =
                    !self.styledChatBubblesEnabled;
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:self.liquidGlassNavEnabled
                ? @"Tắt Liquid Glass" : @"Bật Liquid Glass"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                self.liquidGlassNavEnabled =
                    !self.liquidGlassNavEnabled;
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:@"Xóa ảnh nền"
            style:UIAlertActionStyleDestructive
            handler:^(UIAlertAction *action) {
                [self clearBackgroundImage];
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:@"Thông tin"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                UIAlertController *about =
                [UIAlertController
                    alertControllerWithTitle:@"Messenger BG Plus"
                    message:@"Version 2.0\nAuthor: Đức Duy"
                    preferredStyle:UIAlertControllerStyleAlert];

                [about addAction:[UIAlertAction
                    actionWithTitle:@"Đóng"
                    style:UIAlertActionStyleCancel
                    handler:nil]];

                [presenter presentViewController:about
                                         animated:YES
                                       completion:nil];
            }]];

        [menu addAction:[UIAlertAction
            actionWithTitle:@"Đóng"
            style:UIAlertActionStyleCancel
            handler:nil]];

        if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
            menu.popoverPresentationController.sourceView = presenter.view;
            menu.popoverPresentationController.sourceRect =
                CGRectMake(CGRectGetMidX(presenter.view.bounds),
                           CGRectGetMidY(presenter.view.bounds), 1, 1);
        }

        [presenter presentViewController:menu
                                animated:YES
                              completion:nil];
    });
}

#pragma mark - Startup Toast

- (void)showStartupToast {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;

        if (@available(iOS 13.0, *)) {
            for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
                if (![scene isKindOfClass:UIWindowScene.class]) continue;

                for (UIWindow *candidate in
                     ((UIWindowScene *)scene).windows) {
                    if (candidate.isKeyWindow) {
                        window = candidate;
                        break;
                    }
                }

                if (window) break;
            }
        }

        if (!window) return;

        UIView *oldToast = [window viewWithTag:998897];
        [oldToast removeFromSuperview];

        UIView *toast = [[UIView alloc]
            initWithFrame:CGRectMake(20, 55,
                                     window.bounds.size.width - 40, 66)];

        toast.tag = 998897;
        toast.backgroundColor = BGCard();
        toast.layer.cornerRadius = 16;
        toast.layer.borderWidth = 1;
        toast.layer.borderColor = BGBorder().CGColor;

        UILabel *title = BGCreateLabel(
            @"Messenger BG Plus",
            16,
            UIFontWeightBold,
            UIColor.whiteColor
        );

        title.frame = CGRectMake(16, 9,
                                 toast.bounds.size.width - 32, 24);

        UILabel *subtitle = BGCreateLabel(
            @"Premium Black · Dev by Đức Duy",
            12,
            UIFontWeightRegular,
            BGMuted()
        );

        subtitle.frame = CGRectMake(16, 34,
                                    toast.bounds.size.width - 32, 18);

        [toast addSubview:title];
        [toast addSubview:subtitle];
        [window addSubview:toast];

        toast.alpha = 0;

        [UIView animateWithDuration:0.25 animations:^{
            toast.alpha = 1;
        }];

        dispatch_after(
            dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC),
            dispatch_get_main_queue(), ^{
                [UIView animateWithDuration:0.25 animations:^{
                    toast.alpha = 0;
                } completion:^(BOOL finished) {
                    [toast removeFromSuperview];
                }];
            }
        );
    });
}

@end
