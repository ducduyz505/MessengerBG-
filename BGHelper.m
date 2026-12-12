#import "BGHelper.h"

@interface BGHelper ()
@property (nonatomic, weak) UIView *currentChatContainer;
@property (nonatomic, weak) UIView *currentInboxContainer;
@property (nonatomic, strong) UIControl *overlayBackdrop;
@property (nonatomic, strong) UIControl *startupToastCard;
@property (nonatomic, weak) UILabel *qualityStatusLabel;
@property (nonatomic, weak) UILabel *dimStatusLabel;
@property (nonatomic, assign) BOOL hasShownStartupToast;
@end

@implementation BGHelper

+ (instancetype)sharedInstance {
    static BGHelper *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[BGHelper alloc] init];
    });
    return instance;
}

- (NSString *)savedImagePath {
    NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    return [docs stringByAppendingPathComponent:@"messenger_custom_bg.jpg"];
}

- (BOOL)hasCustomBackground {
    return [[NSFileManager defaultManager] fileExistsAtPath:[self savedImagePath]];
}

- (BOOL)showOnInboxEnabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:@"BG_ShowOnInbox"];
}

- (CGFloat)dimAlpha {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"BG_DimAlpha"] ? [defaults floatForKey:@"BG_DimAlpha"] : 0.35;
}

- (CGFloat)clarityValue {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults objectForKey:@"BG_ClarityValue"]) {
        return [defaults floatForKey:@"BG_ClarityValue"];
    }
    if ([defaults objectForKey:@"BG_BlurAlpha"]) {
        return 1.0 - [defaults floatForKey:@"BG_BlurAlpha"];
    }
    return 1.0;
}

- (CGFloat)blurAlpha {
    return 1.0 - [self clarityValue];
}

- (NSString *)qualityDescriptionForClarity:(CGFloat)clarity {
    if (clarity <= 0.05) return @"144p (Mờ tịt 😵‍💫)";
    if (clarity < 0.25)  return @"360p (Hơi mù 🫠)";
    if (clarity < 0.50)  return @"480p (Tạm ổn 😐)";
    if (clarity < 0.75)  return @"720p HD (Ngon 🙂)";
    if (clarity < 0.96)  return @"1080p (Nét căng 😎)";
    return @"4K 60FPS (Đỉnh 🤩)";
}

- (UIWindow *)activeWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *w in windowScene.windows) {
                if (w.isKeyWindow && !w.hidden && w.bounds.size.width > 0) return w;
            }
            for (UIWindow *w in windowScene.windows) {
                if (!w.hidden && w.bounds.size.width > 0) return w;
            }
        }
    }
    return nil;
}

- (UIViewController *)topMostViewController {
    UIWindow *window = [self activeWindow];
    UIViewController *topVC = window.rootViewController;
    while (topVC.presentedViewController) {
        topVC = topVC.presentedViewController;
    }
    return topVC;
}

- (BOOL)isBubbleCandidateColor:(UIColor *)color {
    if (!color || color == [UIColor clearColor]) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if ([color getRed:&r green:&g blue:&b alpha:&a]) {
        if (a < 0.85) return NO;
        BOOL isMessengerBlue = (r < 0.25 && g > 0.30 && g < 0.75 && b > 0.75);
        BOOL isNearGray = (fabs(r - g) < 0.05 && fabs(g - b) < 0.05);
        BOOL isDarkGray = isNearGray && (r <= 0.32);
        BOOL isLightGray = isNearGray && (r >= 0.82 && r <= 0.96);
        return (isMessengerBlue || isDarkGray || isLightGray);
    }
    CGFloat w = 0;
    if ([color getWhite:&w alpha:&a]) {
        if (a < 0.85) return NO;
        return (w <= 0.32 || (w >= 0.82 && w <= 0.96));
    }
    return NO;
}

- (void)fixChatBubblesInView:(UIView *)root {
    if (!root) return;
    CGFloat w = root.bounds.size.width;
    CGFloat h = root.bounds.size.height;

    if (w >= 34 && w <= 320 && h >= 28 && h <= 600) {
        if ([self isBubbleCandidateColor:root.backgroundColor]) {
            root.layer.cornerRadius = MIN(18.0, h / 2.0);
            root.layer.masksToBounds = YES;
            root.clipsToBounds = YES;
        }
    }

    for (UIView *sub in root.subviews) {
        [self fixChatBubblesInView:sub];
    }
}

- (void)showStartupToast {
    if (self.hasShownStartupToast) return;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self.hasShownStartupToast) return;
        UIWindow *window = [self activeWindow];
        if (!window) return;

        self.hasShownStartupToast = YES;

        CGFloat cardW = 300.0;
        CGFloat cardH = 195.0;

        UIControl *card = [[UIControl alloc] initWithFrame:CGRectMake((window.bounds.size.width - cardW) / 2.0,
                                                                      (window.bounds.size.height - cardH) / 2.0,
                                                                      cardW, cardH)];
        card.layer.cornerRadius = 22.0;
        card.layer.masksToBounds = YES;
        card.layer.zPosition = 999999;
        card.alpha = 0.0;
        card.transform = CGAffineTransformMakeScale(0.85, 0.85);
        [card addTarget:self action:@selector(dismissStartupToast) forControlEvents:UIControlEventTouchUpInside];
        self.startupToastCard = card;

        UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark]];
        blur.frame = card.bounds;
        blur.userInteractionEnabled = NO;
        [card addSubview:blur];

        UIImageView *iconView = [[UIImageView alloc] initWithFrame:CGRectMake((cardW - 30) / 2.0, 16, 30, 30)];
        iconView.image = [UIImage systemImageNamed:@"sparkles"];
        iconView.tintColor = [UIColor systemCyanColor];
        iconView.contentMode = UIViewContentModeScaleAspectFit;
        [card addSubview:iconView];

        UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 50, cardW - 32, 24)];
        titleLabel.text = @"MessengerBG v1.8.3";
        titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
        titleLabel.textColor = [UIColor whiteColor];
        titleLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:titleLabel];

        UILabel *authorLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 74, cardW - 32, 18)];
        authorLabel.text = @"Dev by Đức Duy (QiCutee)";
        authorLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        authorLabel.textColor = [UIColor systemCyanColor];
        authorLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:authorLabel];

        UILabel *bioLabel = [[UILabel alloc] initWithFrame:CGRectMake(18, 100, cardW - 36, 62)];
        bioLabel.text = @"• Hệ điều hành: Cú đêm chuyên nghiệp 🦉\n• Sở trường: Chọc ngoáy UI & đấu tủ điện ⚡\n• Trạng thái: Code bằng đam mê, fix bằng tâm linh 🤡";
        bioLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        bioLabel.textColor = [UIColor colorWithWhite:0.92 alpha:1.0];
        bioLabel.numberOfLines = 3;
        bioLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:bioLabel];

        UILabel *hintLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 168, cardW - 32, 16)];
        hintLabel.text = @"(Tự động ẩn sau 12s • Chạm để đóng)";
        hintLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
        hintLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
        hintLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:hintLabel];

        [window addSubview:card];
        [window bringSubviewToFront:card];

        [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.75 initialSpringVelocity:0.6 options:UIViewAnimationOptionCurveEaseOut animations:^{
            card.alpha = 1.0;
            card.transform = CGAffineTransformIdentity;
        } completion:^(BOOL finished) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(12.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self dismissStartupToast];
            });
        }];
    });
}

- (void)dismissStartupToast {
    if (!self.startupToastCard) return;
    UIView *card = self.startupToastCard;
    self.startupToastCard = nil;

    [UIView animateWithDuration:0.35 animations:^{
        card.alpha = 0.0;
        card.transform = CGAffineTransformMakeScale(0.9, 0.9);
    } completion:^(BOOL finished) {
        [card removeFromSuperview];
    }];
}

- (void)removeAllBackgroundViewsInView:(UIView *)root {
    if (!root) return;
    for (UIView *sub in [root.subviews copy]) {
        if (sub.tag == 998870 || sub.tag == 998880) {
            [sub removeFromSuperview];
        } else {
            [self removeAllBackgroundViewsInView:sub];
        }
    }
}

- (void)renderBackgroundIntoContainer:(UIView *)container withTag:(NSInteger)baseTag {
    if (!container) return;

    UIImageView *bgView = (UIImageView *)[container viewWithTag:baseTag];
    NSString *path = [self savedImagePath];

    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [bgView removeFromSuperview];
        return;
    }

    UIImage *img = [UIImage imageWithContentsOfFile:path];
    if (!img) return;

    if (!bgView) {
        bgView = [[UIImageView alloc] initWithFrame:container.bounds];
        bgView.tag = baseTag;
        bgView.contentMode = UIViewContentModeScaleAspectFill;
        bgView.clipsToBounds = YES;
        bgView.userInteractionEnabled = NO;
        bgView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
        blurView.tag = baseTag + 1;
        blurView.frame = bgView.bounds;
        blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:blurView];

        UIView *dimView = [[UIView alloc] initWithFrame:bgView.bounds];
        dimView.tag = baseTag + 2;
        dimView.backgroundColor = [UIColor blackColor];
        dimView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:dimView];

        [container insertSubview:bgView atIndex:0];
    } else {
        [container sendSubviewToBack:bgView];
    }

    bgView.frame = container.bounds;
    bgView.image = img;

    UIVisualEffectView *blurView = (UIVisualEffectView *)[bgView viewWithTag:baseTag + 1];
    UIView *dimView = [bgView viewWithTag:baseTag + 2];
    blurView.alpha = [self blurAlpha];
    dimView.alpha = [self dimAlpha];
}

- (void)applyBackgroundToChatView:(UIView *)chatContainer {
    if (!chatContainer) return;
    self.currentChatContainer = chatContainer;
    [self renderBackgroundIntoContainer:chatContainer withTag:998870];
}

- (void)applyBackgroundToInboxView:(UIView *)inboxContainer {
    if (!inboxContainer) return;
    self.currentInboxContainer = inboxContainer;

    if (![self showOnInboxEnabled] || ![self hasCustomBackground]) {
        UIView *oldBg = [inboxContainer viewWithTag:998880];
        [oldBg removeFromSuperview];
        return;
    }

    inboxContainer.backgroundColor = [UIColor clearColor];
    [self renderBackgroundIntoContainer:inboxContainer withTag:998880];
}

- (void)refreshAllBackgrounds {
    if (![self hasCustomBackground]) {
        [self removeAllBackgroundViewsInView:[self activeWindow]];
        return;
    }
    if (self.currentChatContainer) {
        [self applyBackgroundToChatView:self.currentChatContainer];
    }
    if (self.currentInboxContainer) {
        [self applyBackgroundToInboxView:self.currentInboxContainer];
    }
}

- (void)showSettingsMenu {
    UIWindow *window = [self activeWindow];
    if (!window) return;

    [self.overlayBackdrop removeFromSuperview];

    UIControl *backdrop = [[UIControl alloc] initWithFrame:window.bounds];
    backdrop.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.45];
    backdrop.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [backdrop addTarget:self action:@selector(closeSettingsMenu) forControlEvents:UIControlEventTouchUpInside];
    self.overlayBackdrop = backdrop;

    CGFloat cardW = 315.0;
    CGFloat cardH = 400.0;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((window.bounds.size.width - cardW) / 2.0,
                                                            (window.bounds.size.height - cardH) / 2.0,
                                                            cardW, cardH)];
    card.backgroundColor = [UIColor secondarySystemBackgroundColor];
    card.layer.cornerRadius = 22.0;
    card.layer.masksToBounds = YES;
    card.userInteractionEnabled = YES;
    card.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                            UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;

    UIVisualEffectView *cardBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterial]];
    cardBlur.frame = card.bounds;
    cardBlur.userInteractionEnabled = NO;
    [card addSubview:cardBlur];

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 20, cardW - 32, 24)];
    titleLabel.text = @"MessengerBG v1.8.3";
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.font = [UIFont systemFontOfSize:19 weight:UIFontWeightBold];
    titleLabel.textColor = [UIColor labelColor];
    [card addSubview:titleLabel];

    UILabel *subLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 46, cardW - 32, 18)];
    subLabel.text = @"Developed by Đức Duy (QiCutee)";
    subLabel.textAlignment = NSTextAlignmentCenter;
    subLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    subLabel.textColor = [UIColor secondaryLabelColor];
    [card addSubview:subLabel];

    UILabel *inboxLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 84, 200, 30)];
    inboxLabel.text = @"Hiện ở màn hình chính:";
    inboxLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [card addSubview:inboxLabel];

    UISwitch *inboxSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(cardW - 71, 83, 51, 31)];
    inboxSwitch.on = [self showOnInboxEnabled];
    [inboxSwitch addTarget:self action:@selector(inboxSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:inboxSwitch];

    UILabel *qualityTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 128, 90, 20)];
    qualityTitleLabel.text = @"Độ nét nền:";
    qualityTitleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [card addSubview:qualityTitleLabel];

    UILabel *qualityValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(108, 128, cardW - 128, 20)];
    qualityValueLabel.text = [self qualityDescriptionForClarity:[self clarityValue]];
    qualityValueLabel.textAlignment = NSTextAlignmentRight;
    qualityValueLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightBold];
    qualityValueLabel.textColor = [UIColor systemBlueColor];
    self.qualityStatusLabel = qualityValueLabel;
    [card addSubview:qualityValueLabel];

    UISlider *claritySlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 152, cardW - 40, 28)];
    claritySlider.minimumValue = 0.0;
    claritySlider.maximumValue = 1.0;
    claritySlider.value = [self clarityValue];
    [claritySlider addTarget:self action:@selector(claritySliderChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:claritySlider];

    UILabel *dimLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 194, 150, 20)];
    dimLabel.text = @"Độ tối nền (Dim):";
    dimLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [card addSubview:dimLabel];

    UILabel *dimValLabel = [[UILabel alloc] initWithFrame:CGRectMake(170, 194, cardW - 190, 20)];
    dimValLabel.text = [NSString stringWithFormat:@"%d%%", (int)round([self dimAlpha] * 100)];
    dimValLabel.textAlignment = NSTextAlignmentRight;
    dimValLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    dimValLabel.textColor = [UIColor secondaryLabelColor];
    self.dimStatusLabel = dimValLabel;
    [card addSubview:dimValLabel];

    UISlider *dimSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 218, cardW - 40, 28)];
    dimSlider.minimumValue = 0.0;
    dimSlider.maximumValue = 0.85;
    dimSlider.value = [self dimAlpha];
    [dimSlider addTarget:self action:@selector(dimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:dimSlider];

    UIButton *pickBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pickBtn.frame = CGRectMake(20, 266, cardW - 40, 38);
    pickBtn.backgroundColor = [UIColor systemBlueColor];
    pickBtn.layer.cornerRadius = 11;
    [pickBtn setTitle:@"Chọn ảnh từ Thư viện" forState:UIControlStateNormal];
    [pickBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pickBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [pickBtn addTarget:self action:@selector(pickPhotoTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:pickBtn];

    UIButton *delBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    delBtn.frame = CGRectMake(20, 312, cardW - 40, 36);
    delBtn.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.18];
    delBtn.layer.cornerRadius = 11;
    [delBtn setTitle:@"Xóa hình nền" forState:UIControlStateNormal];
    [delBtn setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
    delBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [delBtn addTarget:self action:@selector(deletePhotoTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:delBtn];

    UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    doneBtn.frame = CGRectMake(20, 355, cardW - 40, 32);
    [doneBtn setTitle:@"Xong" forState:UIControlStateNormal];
    doneBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    [doneBtn addTarget:self action:@selector(closeSettingsMenu) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:doneBtn];

    [backdrop addSubview:card];
    [window addSubview:backdrop];
}

- (void)closeSettingsMenu {
    [self.overlayBackdrop removeFromSuperview];
    self.overlayBackdrop = nil;
}

- (void)pickPhotoTapped {
    [self closeSettingsMenu];
    UIViewController *topVC = [self topMostViewController];
    if (!topVC) return;

    PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
    config.selectionLimit = 1;
    config.filter = [PHPickerFilter imagesFilter];
    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
    picker.delegate = self;
    [topVC presentViewController:picker animated:YES completion:nil];
}

- (void)deletePhotoTapped {
    [[NSFileManager defaultManager] removeItemAtPath:[self savedImagePath] error:nil];
    [self removeAllBackgroundViewsInView:[self activeWindow]];
    [self closeSettingsMenu];
}

- (void)inboxSwitchChanged:(UISwitch *)sender {
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:@"BG_ShowOnInbox"];
    [self refreshAllBackgrounds];
}

- (void)claritySliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_ClarityValue"];
    self.qualityStatusLabel.text = [self qualityDescriptionForClarity:sender.value];
    [self refreshAllBackgrounds];
}

- (void)dimSliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_DimAlpha"];
    self.dimStatusLabel.text = [NSString stringWithFormat:@"%d%%", (int)round(sender.value * 100)];
    [self refreshAllBackgrounds];
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    PHPickerResult *result = results.firstObject;
    if (!result) return;

    if ([result.itemProvider canLoadObjectOfClass:[UIImage class]]) {
        [result.itemProvider loadObjectOfClass:[UIImage class] completionHandler:^(__kindof id<NSItemProviderReading> object, NSError *error) {
            if ([object isKindOfClass:[UIImage class]]) {
                UIImage *selectedImage = (UIImage *)object;
                NSData *data = UIImageJPEGRepresentation(selectedImage, 0.85);
                [data writeToFile:[self savedImagePath] atomically:YES];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self refreshAllBackgrounds];
                });
            }
        }];
    }
}

@end