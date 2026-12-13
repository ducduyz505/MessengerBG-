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

static NSString * const kBGKeyAntiViewOnce  = @"BG_AntiViewOnceEnabled";
static NSString * const kBGKeyAntiUnsend    = @"BG_AntiUnsendEnabled";
static NSString * const kBGKeyLiquidGlass   = @"BG_LiquidGlassNavEnabled";
static NSString * const kBGKeyNoTyping      = @"BG_DisableTypingEnabled";
static NSString * const kBGKeyAntiSeen      = @"BG_AntiSeenEnabled";

static NSString * const kBGFacebookURL      = @"https://www.facebook.com/share/1DmXbA9zfS/?mibextid=wwXIfr";
static NSString * const kBGTikTokURL        = @"https://www.tiktok.com/@qicute1st?_t=ZS-9CBUqlKdOV8";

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
        _showOnInboxEnabled = [self bgBoolForKey:kBGKeyShowInbox defaultValue:NO];
        _transparentStickerAndInputEnabled = [self bgBoolForKey:kBGKeyTransSticker defaultValue:YES];
        _styledChatBubblesEnabled = [self bgBoolForKey:kBGKeyStyledBubbles defaultValue:YES];
        _bubbleAlpha = [ud objectForKey:kBGKeyBubbleAlpha] ? [ud floatForKey:kBGKeyBubbleAlpha] : 0.82f;
        _backgroundSharpness = [ud objectForKey:kBGKeySharpness] ? [ud floatForKey:kBGKeySharpness] : 1.0f;
        _backgroundDimness = [ud objectForKey:kBGKeyDimness] ? [ud floatForKey:kBGKeyDimness] : 0.0f;

        _antiViewOnceEnabled = [self bgBoolForKey:kBGKeyAntiViewOnce defaultValue:YES];
        _antiUnsendEnabled = [self bgBoolForKey:kBGKeyAntiUnsend defaultValue:YES];
        _liquidGlassNavEnabled = [self bgBoolForKey:kBGKeyLiquidGlass defaultValue:NO];
        _disableTypingIndicatorEnabled = [self bgBoolForKey:kBGKeyNoTyping defaultValue:YES];
        _antiSeenEnabled = [self bgBoolForKey:kBGKeyAntiSeen defaultValue:NO];

        [self reloadBackgroundImage];
    }
    return self;
}

- (void)setShowOnInboxEnabled:(BOOL)v {
    _showOnInboxEnabled = v;
    [self bgSetBool:v forKey:kBGKeyShowInbox];
}

- (void)setTransparentStickerAndInputEnabled:(BOOL)v {
    _transparentStickerAndInputEnabled = v;
    [self bgSetBool:v forKey:kBGKeyTransSticker];
}

- (void)setStyledChatBubblesEnabled:(BOOL)v {
    _styledChatBubblesEnabled = v;
    [self bgSetBool:v forKey:kBGKeyStyledBubbles];
}

- (void)setBubbleAlpha:(CGFloat)a {
    _bubbleAlpha = MAX(0.35f, MIN(1.0f, a));
    [[NSUserDefaults standardUserDefaults] setFloat:(float)_bubbleAlpha forKey:kBGKeyBubbleAlpha];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)setBackgroundSharpness:(CGFloat)s {
    _backgroundSharpness = MAX(0.0f, MIN(1.0f, s));
    [[NSUserDefaults standardUserDefaults] setFloat:(float)_backgroundSharpness forKey:kBGKeySharpness];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)setBackgroundDimness:(CGFloat)d {
    _backgroundDimness = MAX(0.0f, MIN(0.85f, d));
    [[NSUserDefaults standardUserDefaults] setFloat:(float)_backgroundDimness forKey:kBGKeyDimness];
    [[NSUserDefaults standardUserDefaults] synchronize];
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
    bgView.alpha = 0.65f + (0.35f * _backgroundSharpness);

    UIView *dimView = [bgView viewWithTag:kBGDimOverlayTag];
    if (!dimView) {
        dimView = [[UIView alloc] initWithFrame:bgView.bounds];
        dimView.tag = kBGDimOverlayTag;
        dimView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        dimView.userInteractionEnabled = NO;
        [bgView addSubview:dimView];
    } else {
        dimView.frame = bgView.bounds;
    }
    dimView.backgroundColor = [UIColor colorWithWhite:0.0f alpha:_backgroundDimness];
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

- (NSString *)dumpPrivacyCandidates {
    unsigned int imgCount = 0;
    const char **images = objc_copyImageNames(&imgCount);
    NSMutableArray<NSString *> *found = [NSMutableArray array];
    NSArray<NSString *> *keywords = @[@"ephemeral", @"once", @"unsend", @"recall", @"typing", @"composing", @"seen", @"receipt", @"read"];

    for (unsigned int i = 0; i < imgCount && found.count < 30; i++) {
        const char *imgName = images[i];
        if (!imgName) continue;
        NSString *imgStr = [NSString stringWithUTF8String:imgName];
        if ([imgStr containsString:@"/System/Library/"] || [imgStr containsString:@"/usr/lib/"]) {
            continue;
        }
        unsigned int clsCount = 0;
        const char **classes = objc_copyClassNamesForImage(imgName, &clsCount);
        if (!classes) continue;
        for (unsigned int j = 0; j < clsCount && found.count < 30; j++) {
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
    return found.count ? [found componentsJoinedByString:@"\n"] : @"Khong tim thay class khop tu khoa.";
}

- (UIViewController *)bgTopViewController {
    UIViewController *top = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *win in ws.windows) {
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

- (void)refreshVisibleBackgrounds {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *win in ws.windows) {
                [win setNeedsLayout];
                [win layoutIfNeeded];
            }
        }
    }
}

- (void)openExternalLink:(NSString *)urlStr {
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) return;
    if (@available(iOS 10.0, *)) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

- (void)bg_openTikTok {
    [self openExternalLink:kBGTikTokURL];
}

- (void)bg_openFacebook {
    [self openExternalLink:kBGFacebookURL];
}

- (void)showSettingsMenu {
    UIViewController *host = [self bgTopViewController];
    if (!host) return;

    UIViewController *modalVC = [[UIViewController alloc] init];
    modalVC.view.backgroundColor = [UIColor colorWithRed:0.08f green:0.08f blue:0.09f alpha:0.98f];

    UIView *topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, modalVC.view.bounds.size.width, 56)];
    topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(60, 14, modalVC.view.bounds.size.width - 120, 28)];
    titleLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    titleLbl.text = @"Messenger BG Plus";
    titleLbl.textColor = [UIColor whiteColor];
    titleLbl.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    titleLbl.textAlignment = NSTextAlignmentCenter;
    [topBar addSubview:titleLbl];

    UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    doneBtn.frame = CGRectMake(modalVC.view.bounds.size.width - 56, 10, 44, 36);
    doneBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    doneBtn.tintColor = [UIColor whiteColor];
    if (@available(iOS 13.0, *)) {
        [doneBtn setImage:[UIImage systemImageNamed:@"checkmark"] forState:UIControlStateNormal];
    } else {
        [doneBtn setTitle:@"Xong" forState:UIControlStateNormal];
    }
    [doneBtn addTarget:modalVC action:@selector(dismissViewControllerAnimated:completion:) forControlEvents:UIControlEventTouchUpInside];
    [topBar addSubview:doneBtn];
    [modalVC.view addSubview:topBar];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 56, modalVC.view.bounds.size.width, modalVC.view.bounds.size.height - 56)];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [modalVC.view addSubview:scroll];

    CGFloat pad = 16.0f;
    CGFloat w = modalVC.view.bounds.size.width - pad * 2;
    CGFloat y = 8.0f;

    UIView *infoCard = [[UIView alloc] initWithFrame:CGRectMake(pad, y, w, 78)];
    infoCard.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    infoCard.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.08f];
    infoCard.layer.cornerRadius = 16.0f;

    UILabel *verLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, w - 135, 24)];
    verLbl.text = @"Messenger BG Plus • v2.0";
    verLbl.textColor = [UIColor whiteColor];
    verLbl.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    [infoCard addSubview:verLbl];

    UILabel *devLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 40, w - 135, 22)];
    devLbl.text = @"Dev by Đức Duy (QiCutee)";
    devLbl.textColor = [UIColor colorWithWhite:0.75f alpha:1.0f];
    devLbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [infoCard addSubview:devLbl];

    UIButton *ttBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    ttBtn.frame = CGRectMake(w - 112, 13, 98, 24);
    ttBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    ttBtn.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.12f];
    ttBtn.layer.cornerRadius = 8.0f;
    ttBtn.tintColor = [UIColor whiteColor];
    ttBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [ttBtn setTitle:@"TikTok @qicute1st" forState:UIControlStateNormal];
    [ttBtn addTarget:self action:@selector(bg_openTikTok) forControlEvents:UIControlEventTouchUpInside];
    [infoCard addSubview:ttBtn];

    UIButton *fbBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    fbBtn.frame = CGRectMake(w - 112, 41, 98, 24);
    fbBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    fbBtn.backgroundColor = [UIColor colorWithRed:0.10f green:0.45f blue:0.95f alpha:0.25f];
    fbBtn.layer.cornerRadius = 8.0f;
    fbBtn.tintColor = [UIColor colorWithRed:0.45f green:0.72f blue:1.0f alpha:1.0f];
    fbBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [fbBtn setTitle:@"Facebook" forState:UIControlStateNormal];
    [fbBtn addTarget:self action:@selector(bg_openFacebook) forControlEvents:UIControlEventTouchUpInside];
    [infoCard addSubview:fbBtn];

    [scroll addSubview:infoCard];
    y += 94.0f;

    UILabel *secLbl = [[UILabel alloc] initWithFrame:CGRectMake(pad, y, w, 24)];
    secLbl.text = @"Hình nền & Hiển thị";
    secLbl.textColor = [UIColor colorWithWhite:0.88f alpha:1.0f];
    secLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
    [scroll addSubview:secLbl];
    y += 32.0f;

    NSInteger rowCount = [self hasCustomBackground] ? 6 : 5;
    CGFloat rowH = 68.0f;
    UIView *listBox = [[UIView alloc] initWithFrame:CGRectMake(pad, y, w, rowCount * rowH)];
    listBox.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    listBox.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.07f];
    listBox.layer.cornerRadius = 18.0f;
    listBox.clipsToBounds = YES;
    [scroll addSubview:listBox];

    CGFloat curY = 0.0f;

    UIButton *pickRow = [UIButton buttonWithType:UIButtonTypeSystem];
    pickRow.frame = CGRectMake(0, curY, w, rowH);
    pickRow.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [pickRow addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
        [modalVC dismissViewControllerAnimated:YES completion:^{
            [self presentImagePickerFrom:host];
        }];
    }] forControlEvents:UIControlEventTouchUpInside];

    UILabel *pickTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 12, w - 70, 22)];
    pickTitle.text = @"Chọn ảnh nền từ Thư viện";
    pickTitle.textColor = [UIColor whiteColor];
    pickTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [pickRow addSubview:pickTitle];

    UILabel *pickSub = [[UILabel alloc] initWithFrame:CGRectMake(54, 35, w - 70, 20)];
    pickSub.text = [self hasCustomBackground] ? @"Đã có ảnh nền — chạm để đổi ảnh mới" : @"Chạm để chọn ảnh từ bộ sưu tập";
    pickSub.textColor = [UIColor colorWithWhite:0.65f alpha:1.0f];
    pickSub.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    [pickRow addSubview:pickSub];
    [listBox addSubview:pickRow];
    curY += rowH;

    UIView *inboxRow = [[UIView alloc] initWithFrame:CGRectMake(0, curY, w, rowH)];
    UILabel *inboxTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 11, w - 130, 22)];
    inboxTitle.text = @"Hiện ở màn hình chính";
    inboxTitle.textColor = [UIColor whiteColor];
    inboxTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [inboxRow addSubview:inboxTitle];

    UILabel *inboxSub = [[UILabel alloc] initWithFrame:CGRectMake(54, 33, w - 130, 22)];
    inboxSub.text = @"Hiển thị ảnh nền ở danh sách đoạn chat";
    inboxSub.textColor = [UIColor colorWithWhite:0.65f alpha:1.0f];
    inboxSub.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    [inboxRow addSubview:inboxSub];

    UISwitch *inboxSw = [[UISwitch alloc] initWithFrame:CGRectMake(w - 66, 18, 51, 31)];
    inboxSw.on = _showOnInboxEnabled;
    [inboxSw addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
        self.showOnInboxEnabled = inboxSw.isOn;
        [self refreshVisibleBackgrounds];
    }] forControlEvents:UIControlEventValueChanged];
    [inboxRow addSubview:inboxSw];
    [listBox addSubview:inboxRow];
    curY += rowH;

    UIView *sharpRow = [[UIView alloc] initWithFrame:CGRectMake(0, curY, w, rowH)];
    UILabel *sharpTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 10, w - 165, 20)];
    sharpTitle.text = @"Độ nét nền";
    sharpTitle.textColor = [UIColor whiteColor];
    sharpTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [sharpRow addSubview:sharpTitle];

    UILabel *sharpBadge = [[UILabel alloc] initWithFrame:CGRectMake(w - 122, 10, 108, 20)];
    sharpBadge.text = @"4K 60FPS (Đỉnh)";
    sharpBadge.textColor = [UIColor systemYellowColor];
    sharpBadge.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    sharpBadge.textAlignment = NSTextAlignmentRight;
    [sharpRow addSubview:sharpBadge];

    UISlider *sharpSl = [[UISlider alloc] initWithFrame:CGRectMake(54, 34, w - 70, 24)];
    sharpSl.minimumValue = 0.0f;
    sharpSl.maximumValue = 1.0f;
    sharpSl.value = (float)_backgroundSharpness;
    [sharpSl addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
        self.backgroundSharpness = sharpSl.value;
        [self refreshVisibleBackgrounds];
    }] forControlEvents:UIControlEventValueChanged];
    [sharpRow addSubview:sharpSl];
    [listBox addSubview:sharpRow];
    curY += rowH;

    UIView *dimRow = [[UIView alloc] initWithFrame:CGRectMake(0, curY, w, rowH)];
    UILabel *dimTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 10, w - 120, 20)];
    dimTitle.text = @"Độ tối nền (Dim)";
    dimTitle.textColor = [UIColor whiteColor];
    dimTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [dimRow addSubview:dimTitle];

    UILabel *dimValLbl = [[UILabel alloc] initWithFrame:CGRectMake(w - 74, 10, 60, 20)];
    dimValLbl.text = [NSString stringWithFormat:@"%d%%", (int)round(_backgroundDimness * 100.0f)];
    dimValLbl.textColor = [UIColor colorWithWhite:0.75f alpha:1.0f];
    dimValLbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    dimValLbl.textAlignment = NSTextAlignmentRight;
    [dimRow addSubview:dimValLbl];

    UISlider *dimSl = [[UISlider alloc] initWithFrame:CGRectMake(54, 34, w - 70, 24)];
    dimSl.minimumValue = 0.0f;
    dimSl.maximumValue = 0.85f;
    dimSl.value = (float)_backgroundDimness;
    [dimSl addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
        self.backgroundDimness = dimSl.value;
        dimValLbl.text = [NSString stringWithFormat:@"%d%%", (int)round(self.backgroundDimness * 100.0f)];
        [self refreshVisibleBackgrounds];
    }] forControlEvents:UIControlEventValueChanged];
    [dimRow addSubview:dimSl];
    [listBox addSubview:dimRow];
    curY += rowH;

    UIView *stRow = [[UIView alloc] initWithFrame:CGRectMake(0, curY, w, rowH)];
    UILabel *stTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 11, w - 130, 22)];
    stTitle.text = @"Trong suốt khay Sticker / GIPHY";
    stTitle.textColor = [UIColor whiteColor];
    stTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [stRow addSubview:stTitle];

    UILabel *stSub = [[UILabel alloc] initWithFrame:CGRectMake(54, 33, w - 130, 22)];
    stSub.text = @"Làm trong suốt khay nhãn dán, avatar, GIF & nhạc";
    stSub.textColor = [UIColor colorWithWhite:0.65f alpha:1.0f];
    stSub.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    [stRow addSubview:stSub];

    UISwitch *stSw = [[UISwitch alloc] initWithFrame:CGRectMake(w - 66, 18, 51, 31)];
    stSw.on = _transparentStickerAndInputEnabled;
    [stSw addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
        self.transparentStickerAndInputEnabled = stSw.isOn;
        [self refreshVisibleBackgrounds];
    }] forControlEvents:UIControlEventValueChanged];
    [stRow addSubview:stSw];
    [listBox addSubview:stRow];
    curY += rowH;

    if ([self hasCustomBackground]) {
        UIButton *delRow = [UIButton buttonWithType:UIButtonTypeSystem];
        delRow.frame = CGRectMake(0, curY, w, rowH);
        [delRow addAction:[UIAction actionWithHandler:^(__unused UIAction *action) {
            [self clearBackgroundImage];
            [self refreshVisibleBackgrounds];
            [modalVC dismissViewControllerAnimated:YES completion:nil];
        }] forControlEvents:UIControlEventTouchUpInside];

        UILabel *delTitle = [[UILabel alloc] initWithFrame:CGRectMake(54, 12, w - 70, 22)];
        delTitle.text = @"Xóa hình nền hiện tại";
        delTitle.textColor = [UIColor systemRedColor];
        delTitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        [delRow addSubview:delTitle];

        UILabel *delSub = [[UILabel alloc] initWithFrame:CGRectMake(54, 35, w - 70, 20)];
        delSub.text = @"Xóa file ảnh nền khỏi bộ nhớ";
        delSub.textColor = [UIColor colorWithWhite:0.60f alpha:1.0f];
        delSub.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        [delRow addSubview:delSub];
        [listBox addSubview:delRow];
        curY += rowH;
    }

    y += curY + 12.0f;
    UILabel *noteLbl = [[UILabel alloc] initWithFrame:CGRectMake(pad, y, w, 40)];
    noteLbl.text = @"Chủ đề xanh mặc định nếu bị 4 góc đen có thể đổi chủ đề khác.";
    noteLbl.textColor = [UIColor colorWithWhite:0.58f alpha:1.0f];
    noteLbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    noteLbl.numberOfLines = 2;
    [scroll addSubview:noteLbl];

    scroll.contentSize = CGSizeMake(modalVC.view.bounds.size.width, y + 64.0f);
    [host presentViewController:modalVC animated:YES completion:nil];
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

- (void)bg_dismissStartupCard:(UITapGestureRecognizer *)sender {
    [sender.view removeFromSuperview];
}

- (void)showStartupToast {
    UIViewController *host = [self bgTopViewController];
    if (!host || !host.view) return;

    CGFloat w = MIN(host.view.bounds.size.width - 36.0f, 360.0f);
    CGFloat h = 230.0f;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((host.view.bounds.size.width - w) * 0.5f,
                                                            (host.view.bounds.size.height - h) * 0.5f,
                                                            w, h)];
    card.backgroundColor = [UIColor colorWithRed:0.12f green:0.12f blue:0.13f alpha:0.96f];
    card.layer.cornerRadius = 24.0f;
    card.layer.masksToBounds = YES;

    UILabel *t1 = [[UILabel alloc] initWithFrame:CGRectMake(16, 48, w - 32, 30)];
    t1.text = @"Messenger BG Plus";
    t1.textColor = [UIColor whiteColor];
    t1.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    t1.textAlignment = NSTextAlignmentCenter;
    [card addSubview:t1];

    UILabel *t2 = [[UILabel alloc] initWithFrame:CGRectMake(16, 80, w - 32, 24)];
    t2.text = @"Dev by Đức Duy (QiCutee)";
    t2.textColor = [UIColor colorWithRed:0.25f green:0.65f blue:1.0f alpha:1.0f];
    t2.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    t2.textAlignment = NSTextAlignmentCenter;
    [card addSubview:t2];

    UILabel *t3 = [[UILabel alloc] initWithFrame:CGRectMake(20, 114, w - 40, 62)];
    t3.text = @"• Hệ điều hành: Cú đêm chuyên nghiệp\n• Sở trường: Chọc ngoáy UI & đấu tủ điện\n• Trạng thái: Code bằng đam mê, fix bằng tâm linh";
    t3.textColor = [UIColor colorWithWhite:0.90f alpha:1.0f];
    t3.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    t3.numberOfLines = 3;
    t3.textAlignment = NSTextAlignmentCenter;
    [card addSubview:t3];

    UILabel *t4 = [[UILabel alloc] initWithFrame:CGRectMake(16, 192, w - 32, 20)];
    t4.text = @"(Tự động ẩn sau 12s • Chạm để đóng)";
    t4.textColor = [UIColor colorWithWhite:0.65f alpha:1.0f];
    t4.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    t4.textAlignment = NSTextAlignmentCenter;
    [card addSubview:t4];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bg_dismissStartupCard:)];
    [card addGestureRecognizer:tap];
    [host.view addSubview:card];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(12.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (card.superview) {
            [UIView animateWithDuration:0.25 animations:^{
                card.alpha = 0.0f;
            } completion:^(__unused BOOL finished) {
                [card removeFromSuperview];
            }];
        }
    });
}

@end