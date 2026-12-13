#import "BGHelper.h"
#import <objc/runtime.h>

static NSInteger const kBGChatBgTag   = 998870;
static NSInteger const kBGInboxBgTag  = 998880;
static NSInteger const kBGGlassNavTag = 998890;
static NSString * const kBGImageFileName = @"messenger_bg_custom.jpg";

static NSString * const kBGKeyShowInbox      = @"BG_ShowOnInboxEnabled";
static NSString * const kBGKeyTransSticker   = @"BG_TransparentStickerInputEnabled";
static NSString * const kBGKeyStyledBubbles  = @"BG_StyledChatBubblesEnabled";
static NSString * const kBGKeyBubbleAlpha    = @"BG_BubbleAlpha";

static NSString * const kBGKeyAntiViewOnce   = @"BG_AntiViewOnceEnabled";
static NSString * const kBGKeyAntiUnsend     = @"BG_AntiUnsendEnabled";
static NSString * const kBGKeyLiquidGlass    = @"BG_LiquidGlassNavEnabled";
static NSString * const kBGKeyNoTyping       = @"BG_DisableTypingEnabled";
static NSString * const kBGKeyAntiSeen       = @"BG_AntiSeenEnabled";

@implementation BGHelper {
    UIImage *_cachedBGImage;
}

+ (instancetype)sharedInstance {
    static BGHelper *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (BOOL)bgBoolForKey:(NSString *)key defaultValue:(BOOL)defVal {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:key] ? [ud boolForKey:key] : defVal;
}

- (void)bgSetBool:(BOOL)val forKey:(NSString *)key {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:val forKey:key];
    [ud synchronize];
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _showOnInboxEnabled = [self bgBoolForKey:kBGKeyShowInbox defaultValue:YES];
        _transparentStickerAndInputEnabled = [self bgBoolForKey:kBGKeyTransSticker defaultValue:YES];
        _styledChatBubblesEnabled = [self bgBoolForKey:kBGKeyStyledBubbles defaultValue:YES];
        _bubbleAlpha = [ud objectForKey:kBGKeyBubbleAlpha] ? [ud floatForKey:kBGKeyBubbleAlpha] : 0.82f;

        _antiViewOnceEnabled = [self bgBoolForKey:kBGKeyAntiViewOnce defaultValue:YES];
        _antiUnsendEnabled = [self bgBoolForKey:kBGKeyAntiUnsend defaultValue:YES];
        _liquidGlassNavEnabled = [self bgBoolForKey:kBGKeyLiquidGlass defaultValue:YES];
        _disableTypingIndicatorEnabled = [self bgBoolForKey:kBGKeyNoTyping defaultValue:YES];
        _antiSeenEnabled = [self bgBoolForKey:kBGKeyAntiSeen defaultValue:NO];

        [self reloadBackgroundImage];
    }
    return self;
}

- (void)setShowOnInboxEnabled:(BOOL)v { _showOnInboxEnabled = v; [self bgSetBool:v forKey:kBGKeyShowInbox]; }
- (void)setTransparentStickerAndInputEnabled:(BOOL)v { _transparentStickerAndInputEnabled = v; [self bgSetBool:v forKey:kBGKeyTransSticker]; }
- (void)setStyledChatBubblesEnabled:(BOOL)v { _styledChatBubblesEnabled = v; [self bgSetBool:v forKey:kBGKeyStyledBubbles]; }
- (void)setBubbleAlpha:(CGFloat)a {
    _bubbleAlpha = MAX(0.35f, MIN(1.0f, a));
    [[NSUserDefaults standardUserDefaults] setFloat:(float)_bubbleAlpha forKey:kBGKeyBubbleAlpha];
}
- (void)setAntiViewOnceEnabled:(BOOL)v { _antiViewOnceEnabled = v; [self bgSetBool:v forKey:kBGKeyAntiViewOnce]; }
- (void)setAntiUnsendEnabled:(BOOL)v { _antiUnsendEnabled = v; [self bgSetBool:v forKey:kBGKeyAntiUnsend]; }
- (void)setLiquidGlassNavEnabled:(BOOL)v { _liquidGlassNavEnabled = v; [self bgSetBool:v forKey:kBGKeyLiquidGlass]; }
- (void)setDisableTypingIndicatorEnabled:(BOOL)v { _disableTypingIndicatorEnabled = v; [self bgSetBool:v forKey:kBGKeyNoTyping]; }
- (void)setAntiSeenEnabled:(BOOL)v { _antiSeenEnabled = v; [self bgSetBool:v forKey:kBGKeyAntiSeen]; }

- (NSString *)backgroundFilePath {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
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

- (BOOL)hasCustomBackground { return _cachedBGImage != nil; }
- (UIImage *)currentBackgroundImage { return _cachedBGImage; }

- (void)saveBackgroundImage:(UIImage *)image {
    NSData *data = UIImageJPEGRepresentation(image, 0.88f);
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

- (void)applyImage:(UIImage *)image toContainer:(UIView *)containerView withTag:(NSInteger)tag {
    if (!containerView || !image) return;

    UIImageView *bgView = (UIImageView *)[containerView viewWithTag:tag];
    if (!bgView) {
        bgView = [[UIImageView alloc] initWithFrame:containerView.bounds];
        bgView.tag = tag;
        bgView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        bgView.contentMode = UIViewContentModeScaleAspectFill;
        bgView.clipsToBounds = YES;
        bgView.userInteractionEnabled = NO;
        [containerView insertSubview:bgView atIndex:0];
    } else {
        bgView.frame = containerView.bounds;
        if ([containerView.subviews firstObject] != bgView) {
            [containerView sendSubviewToBack:bgView];
        }
    }
    bgView.image = image;
}

- (void)applyBackgroundToChatView:(UIView *)containerView {
    if (![self hasCustomBackground]) {
        [[containerView viewWithTag:kBGChatBgTag] removeFromSuperview];
        return;
    }
    [self applyImage:_cachedBGImage toContainer:containerView withTag:kBGChatBgTag];
}

- (void)applyBackgroundToInboxView:(UIView *)containerView {
    if (![self hasCustomBackground] || !_showOnInboxEnabled) {
        [[containerView viewWithTag:kBGInboxBgTag] removeFromSuperview];
        return;
    }
    [self applyImage:_cachedBGImage toContainer:containerView withTag:kBGInboxBgTag];
}

- (void)styleChatBubblesInView:(UIView *)rootView {
    if (!_styledChatBubblesEnabled || !rootView) return;

    for (UIView *sub in rootView.subviews) {
        CGFloat w = sub.bounds.size.width;
        CGFloat h = sub.bounds.size.height;
        BOOL looksLikeBubble = (w >= 44 && w <= rootView.bounds.size.width * 0.82 && h >= 28 && h <= 420);

        if (looksLikeBubble && sub.backgroundColor && ![sub.backgroundColor isEqual:[UIColor clearColor]]) {
            CGFloat r = 0, g = 0, b = 0, a = 0;
            if ([sub.backgroundColor getRed:&r green:&g blue:&b alpha:&a] && a > 0.05f) {
                sub.backgroundColor = [UIColor colorWithRed:r green:g blue:b alpha:_bubbleAlpha];
                sub.opaque = NO;
            }
        }
        [self styleChatBubblesInView:sub];
    }
}

- (void)applyLiquidGlassNavIfAvailable:(UIViewController *)vc {
    if (!_liquidGlassNavEnabled || !vc.navigationController) return;
    Class glassEffectCls = NSClassFromString(@"UIGlassEffect");
    Class glassEffectViewCls = NSClassFromString(@"UIVisualEffectView");
    if (!glassEffectCls || !glassEffectViewCls) return;

    UINavigationBar *bar = vc.navigationController.navigationBar;
    if (!bar) return;

    bar.translucent = YES;
    UINavigationBarAppearance *app = [[UINavigationBarAppearance alloc] init];
    app.backgroundColor = [UIColor clearColor];
    app.backgroundImage = [[UIImage alloc] init];
    app.shadowColor = [UIColor clearColor];
    bar.standardAppearance = app;
    bar.scrollEdgeAppearance = app;

    if (![bar viewWithTag:kBGGlassNavTag]) {
        id effect = [[glassEffectCls alloc] init];
        if ([effect isKindOfClass:[UIVisualEffect class]]) {
            UIVisualEffectView *glassView = [[glassEffectViewCls alloc] initWithEffect:(UIVisualEffect *)effect];
            glassView.tag = kBGGlassNavTag;
            glassView.frame = bar.bounds;
            glassView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            glassView.userInteractionEnabled = NO;
            [bar insertSubview:glassView atIndex:0];
        }
    }
}

- (NSString *)dumpPrivacyCandidates {
    unsigned int imgCount = 0;
    const char **images = objc_copyImageNames(&imgCount);
    NSMutableArray<NSString *> *found = [NSMutableArray array];
    NSArray<NSString *> *keywords = @[@"ephemeral", @"once", @"unsend", @"recall", @"typing", @"composing", @"seen", @"receipt", @"read"];

    for (unsigned int i = 0; i < imgCount && found.count < 40; i++) {
        const char *imgName = images[i];
        if (!imgName) continue;
        NSString *imgStr = [NSString stringWithUTF8String:imgName];
        // Chỉ quét binary chính và các framework của app/Meta cho nhanh
        if ([imgStr containsString:@"/System/Library/"] || [imgStr containsString:@"/usr/lib/"]) {
            continue;
        }

        unsigned int clsCount = 0;
        const char **classes = objc_copyClassNamesForImage(imgName, &clsCount);
        if (!classes) continue;

        for (unsigned int j = 0; j < clsCount && found.count < 40; j++) {
            NSString *clsName = [NSString stringWithUTF8String:classes[j]];
            NSString *lower = [clsName lowercaseString];
            for (NSString *kw in keywords) {
                if ([lower containsString:kw]) {
                    [found addObject:clsName];
                    break;
                }
            }
        }
        free(classes);
    }
    if (images) free(images);

    return found.count ? [found componentsJoinedByString:@"\n"] : @"Khong tim thay ten class khop tu khoa.";
}

- (UIViewController *)bgTopViewController {
    UIViewController *top = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *win in scene.windows) {
                if (win.isKeyWindow) {
                    top = win.rootViewController;
                    break;
                }
            }
        }
    }
    while (top.presentedViewController) {
        top = top.presentedViewController;
    }
    return top;
}

- (NSString *)stateLabel:(BOOL)on { return on ? @"Bật" : @"Tắt"; }

- (void)showSettingsMenu {
    UIViewController *host = [self bgTopViewController];
    if (!host) return;

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Messenger BG Plus (Đức Duy)"
                                                                    message:@"Nền, sticker, bong bóng & quyền riêng tư"
                                                             preferredStyle:UIAlertControllerStyleActionSheet];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Chọn ảnh nền từ thư viện"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        [self presentImagePickerFrom:host];
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Chống xem ảnh 1 lần: %@", [self stateLabel:_antiViewOnceEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.antiViewOnceEnabled = !self.antiViewOnceEnabled;
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Chống thu hồi tin nhắn: %@", [self stateLabel:_antiUnsendEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.antiUnsendEnabled = !self.antiUnsendEnabled;
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Tắt trạng thái Đang gõ: %@", [self stateLabel:_disableTypingIndicatorEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.disableTypingIndicatorEnabled = !self.disableTypingIndicatorEnabled;
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Tắt báo Đã xem: %@", [self stateLabel:_antiSeenEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.antiSeenEnabled = !self.antiSeenEnabled;
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Điều hướng Liquid Glass: %@", [self stateLabel:_liquidGlassNavEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.liquidGlassNavEnabled = !self.liquidGlassNavEnabled;
        [self refreshVisibleBackgrounds];
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Trong suốt khay sticker/nhập: %@", [self stateLabel:_transparentStickerAndInputEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.transparentStickerAndInputEnabled = !self.transparentStickerAndInputEnabled;
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Nền ở hộp thoại: %@", [self stateLabel:_showOnInboxEnabled]]
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        self.showOnInboxEnabled = !self.showOnInboxEnabled;
        [self refreshVisibleBackgrounds];
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Dò class riêng tư (check runtime)"
                                             style:UIAlertActionStyleDefault
                                           handler:^(__unused UIAlertAction *a) {
        NSString *res = [self dumpPrivacyCandidates];
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Class ứng viên"
                                                                      message:res
                                                               preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Đóng" style:UIAlertActionStyleCancel handler:nil]];
        [host presentViewController:alert animated:YES completion:nil];
    }]];

    if ([self hasCustomBackground]) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Xóa ảnh nền hiện tại"
                                                 style:UIAlertActionStyleDestructive
                                               handler:^(__unused UIAlertAction *a) {
            [self clearBackgroundImage];
            [self refreshVisibleBackgrounds];
        }]];
    }

    [sheet addAction:[UIAlertAction actionWithTitle:@"Đóng" style:UIAlertActionStyleCancel handler:nil]];
    [host presentViewController:sheet animated:YES completion:nil];
}

- (void)refreshVisibleBackgrounds {
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *win in scene.windows) {
                [win setNeedsLayout];
                [win layoutIfNeeded];
            }
        }
    }
}

- (void)presentImagePickerFrom:(UIViewController *)host {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.delegate = (id<UIImagePickerControllerDelegate, UINavigationControllerDelegate>)self;
    [host presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *picked = info[UIImagePickerControllerOriginalImage] ?: info[UIImagePickerControllerEditedImage];
    if (picked) {
        [self saveBackgroundImage:picked];
        [self refreshVisibleBackgrounds];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)showStartupToast {}

@end