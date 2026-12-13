#import "BGHelper.h"

@interface BGPlusRow : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy, nullable) NSString *subtitle;
@property (nonatomic, copy, nullable) NSString *symbol;
@property (nonatomic, assign) NSInteger kind; // 0: Switch, 1: Slider, 2: Action
@property (nonatomic, copy, nullable) NSString *key;
@property (nonatomic, assign) BOOL defaultBool;
@property (nonatomic, assign) float minVal;
@property (nonatomic, assign) float maxVal;
@property (nonatomic, assign) float defaultFloat;
@property (nonatomic, copy, nullable) NSString *(^formatVal)(float v);
@property (nonatomic, assign) BOOL destructive;
@property (nonatomic, copy, nullable) void (^actionBlock)(UIViewController *hostVC);
@end

@implementation BGPlusRow
@end

@interface BGPlusGroup : NSObject
@property (nonatomic, copy) NSString *header;
@property (nonatomic, copy, nullable) NSString *footer;
@property (nonatomic, strong) NSArray<BGPlusRow *> *rows;
@end

@implementation BGPlusGroup
@end

@interface BGPlusSettingsVC : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) NSArray<BGPlusGroup *> *groups;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy, nullable) void (^onChanged)(void);
@end

@implementation BGPlusSettingsVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.title = @"Messenger BG Plus";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                                                           target:self
                                                                                           action:@selector(closeSelf)];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60.0;
    self.tableView.tableHeaderView = [self buildHeaderBanner];
    [self.view addSubview:self.tableView];
}

- (UIView *)buildHeaderBanner {
    CGFloat w = CGRectGetWidth(self.view.bounds) ?: 375.0;
    UIView *wrap = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 96)];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16, 12, w - 32, 72)];
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
    card.layer.cornerRadius = 16.0;
    card.layer.masksToBounds = YES;
    [wrap addSubview:card];

    UILabel *tLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, CGRectGetWidth(card.bounds) - 32, 24)];
    tLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    tLbl.text = @"Messenger BG Plus • v1.9";
    tLbl.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    [card addSubview:tLbl];

    UILabel *sLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 38, CGRectGetWidth(card.bounds) - 32, 20)];
    sLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    sLbl.text = @"Dev by Đức Duy (QiCutee)";
    sLbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    sLbl.textColor = [UIColor secondaryLabelColor];
    [card addSubview:sLbl];

    return wrap;
}

- (void)closeSelf {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.groups.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.groups[section].rows.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.groups[section].header;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.groups[section].footer;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    BGPlusRow *row = self.groups[indexPath.section].rows[indexPath.row];
    NSString *cellId = [NSString stringWithFormat:@"BGPlus_%ld_%ld_%ld", (long)indexPath.section, (long)indexPath.row, (long)row.kind];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.selectionStyle = (row.kind == 2) ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
    }

    cell.textLabel.text = row.title;
    cell.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    cell.textLabel.textColor = row.destructive ? [UIColor systemRedColor] : [UIColor labelColor];

    cell.detailTextLabel.text = row.subtitle;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    cell.detailTextLabel.numberOfLines = 2;

    if (row.symbol.length > 0) {
        if (@available(iOS 13.0, *)) {
            cell.imageView.image = [UIImage systemImageNamed:row.symbol];
            cell.imageView.tintColor = row.destructive ? [UIColor systemRedColor] : [UIColor systemBlueColor];
        }
    }

    cell.accessoryView = nil;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSInteger tagCode = (indexPath.section << 12) | indexPath.row;

    if (row.kind == 0) {
        BOOL on = (row.key.length > 0 && [ud objectForKey:row.key] != nil) ? [ud boolForKey:row.key] : row.defaultBool;
        if (row.key.length > 0 && [ud objectForKey:row.key] == nil) [ud setBool:on forKey:row.key];
        UISwitch *sw = [UISwitch new];
        sw.on = on;
        sw.tag = tagCode;
        [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if (row.kind == 1) {
        float val = (row.key.length > 0 && [ud objectForKey:row.key] != nil) ? [ud floatForKey:row.key] : row.defaultFloat;
        if (row.key.length > 0 && [ud objectForKey:row.key] == nil) [ud setFloat:val forKey:row.key];

        UIView *box = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 175, 44)];
        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 175, 16)];
        lbl.tag = 5566;
        lbl.textAlignment = NSTextAlignmentRight;
        lbl.font = [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightMedium];
        lbl.textColor = [UIColor secondaryLabelColor];
        lbl.text = row.formatVal ? row.formatVal(val) : [NSString stringWithFormat:@"%.0f%%", val * 100];
        [box addSubview:lbl];

        UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(0, 16, 175, 26)];
        sl.minimumValue = row.minVal;
        sl.maximumValue = row.maxVal;
        sl.value = val;
        sl.tag = tagCode;
        [sl addTarget:self action:@selector(onSlider:) forControlEvents:UIControlEventValueChanged];
        [box addSubview:sl];

        cell.accessoryView = box;
    }

    return cell;
}

- (BGPlusRow *)rowFromTag:(NSInteger)tag {
    NSInteger s = (tag >> 12) & 0xFFF;
    NSInteger r = tag & 0xFFF;
    if (s < self.groups.count && r < self.groups[s].rows.count) return self.groups[s].rows[r];
    return nil;
}

- (void)onSwitch:(UISwitch *)sender {
    BGPlusRow *row = [self rowFromTag:sender.tag];
    if (!row) return;
    if (row.key.length > 0) [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:row.key];
    if (self.onChanged) self.onChanged();
}

- (void)onSlider:(UISlider *)sender {
    BGPlusRow *row = [self rowFromTag:sender.tag];
    if (!row) return;
    if (row.key.length > 0) [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:row.key];
    UILabel *lbl = [sender.superview viewWithTag:5566];
    if (lbl) lbl.text = row.formatVal ? row.formatVal(sender.value) : [NSString stringWithFormat:@"%.0f%%", sender.value * 100];
    if (self.onChanged) self.onChanged();
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    BGPlusRow *row = self.groups[indexPath.section].rows[indexPath.row];
    if (row.kind == 2 && row.actionBlock) row.actionBlock(self);
}

@end

@interface BGHelper ()
@property (nonatomic, weak) UIView *currentChatContainer;
@property (nonatomic, weak) UIView *currentInboxContainer;
@property (nonatomic, strong) UIControl *startupToastCard;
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

#pragma mark - Công thức đường dẫn file

- (NSString *)documentsDirectory {
    return [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
}

- (NSString *)pathInDocuments:(NSString *)fileName {
    return [[self documentsDirectory] stringByAppendingPathComponent:fileName];
}

- (NSString *)pathInSubfolder:(NSString *)folderName fileName:(NSString *)fileName {
    NSString *dir = [[self documentsDirectory] stringByAppendingPathComponent:folderName];
    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:dir]) {
        [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [dir stringByAppendingPathComponent:fileName];
}

- (NSString *)savedImagePath {
    return [self pathInDocuments:@"messenger_custom_bg.jpg"];
}

#pragma mark - Cấu hình

- (BOOL)hasCustomBackground {
    return [[NSFileManager defaultManager] fileExistsAtPath:[self savedImagePath]];
}

- (BOOL)showOnInboxEnabled {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:@"BGPlus_ShowOnInbox"] ? [ud boolForKey:@"BGPlus_ShowOnInbox"] : NO;
}

- (BOOL)clearStickerTrayEnabled {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:@"BGPlus_ClearSticker"] ? [ud boolForKey:@"BGPlus_ClearSticker"] : YES;
}

- (BOOL)showStartupToastEnabled {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return [ud objectForKey:@"BGPlus_ShowToast"] ? [ud boolForKey:@"BGPlus_ShowToast"] : YES;
}

- (CGFloat)dimAlpha {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if ([ud objectForKey:@"BGPlus_DimAlpha"]) return [ud floatForKey:@"BGPlus_DimAlpha"];
    return [ud objectForKey:@"BG_DimAlpha"] ? [ud floatForKey:@"BG_DimAlpha"] : 0.35;
}

- (CGFloat)clarityValue {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if ([ud objectForKey:@"BGPlus_ClarityValue"]) return [ud floatForKey:@"BGPlus_ClarityValue"];
    if ([ud objectForKey:@"BG_ClarityValue"]) return [ud floatForKey:@"BG_ClarityValue"];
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

- (void)resetAllSettings {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSArray<NSString *> *keys = @[
        @"BGPlus_ShowOnInbox", @"BGPlus_ClearSticker", @"BGPlus_ShowToast",
        @"BGPlus_DimAlpha", @"BGPlus_ClarityValue",
        @"BGPlus_AntiViewOnce", @"BGPlus_AntiRecall", @"BGPlus_NoRead",
        @"BGPlus_NoTyping", @"BGPlus_CustomSound", @"BGPlus_CallRecord",
        @"BGPlus_StoriesPlus", @"BGPlus_CustomNav", @"BGPlus_LiquidGlass",
        @"BG_ShowOnInbox", @"BG_DimAlpha", @"BG_ClarityValue", @"BG_BlurAlpha"
    ];
    for (NSString *k in keys) {
        [ud removeObjectForKey:k];
    }
    [ud synchronize];
    [self refreshAllBackgrounds];
}

#pragma mark - Window & Controller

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

#pragma mark - Bong bóng chat & khay Sticker

- (BOOL)isBubbleCandidateColor:(UIColor *)color {
    if (!color || color == [UIColor clearColor]) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if ([color getRed:&r green:&g blue:&b alpha:&a]) {
        if (a < 0.80) return NO;
        BOOL isMessengerBlue = (r < 0.35 && g > 0.25 && g < 0.85 && b > 0.65);
        BOOL isNearGray = (fabs(r - g) < 0.06 && fabs(g - b) < 0.06);
        BOOL isDarkGray = isNearGray && (r <= 0.35);
        BOOL isLightGray = isNearGray && (r >= 0.80 && r <= 0.98);
        return (isMessengerBlue || isDarkGray || isLightGray);
    }
    CGFloat w = 0;
    if ([color getWhite:&w alpha:&a]) {
        if (a < 0.80) return NO;
        return (w <= 0.35 || (w >= 0.80 && w <= 0.98));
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

- (void)applyTransparentStickerTrayInView:(UIView *)root {
    if (!root || ![self hasCustomBackground] || ![self clearStickerTrayEnabled]) return;
    NSString *cls = NSStringFromClass([root class]);
    if ([cls containsString:@"Sticker"] || [cls containsString:@"Giphy"] || [cls containsString:@"GIF"]) {
        if (![root isKindOfClass:[UIImageView class]]) {
            root.backgroundColor = [UIColor clearColor];
            root.opaque = NO;
        }
    }
    for (UIView *sub in root.subviews) {
        [self applyTransparentStickerTrayInView:sub];
    }
}

#pragma mark - Popup chào khởi động

- (void)showStartupToast {
    if (self.hasShownStartupToast || ![self showStartupToastEnabled]) return;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self.hasShownStartupToast) return;
        UIWindow *window = [self activeWindow];
        if (!window) return;

        self.hasShownStartupToast = YES;

        CGFloat cardW = 304.0;
        CGFloat cardH = 202.0;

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

        UIImageView *iconView = [[UIImageView alloc] initWithFrame:CGRectMake((cardW - 28) / 2.0, 14, 28, 28)];
        if (@available(iOS 13.0, *)) {
            iconView.image = [UIImage systemImageNamed:@"sparkles"];
        }
        iconView.tintColor = [UIColor systemCyanColor];
        iconView.contentMode = UIViewContentModeScaleAspectFit;
        [card addSubview:iconView];

        UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(14, 46, cardW - 28, 24)];
        titleLabel.text = @"Messenger BG Plus";
        titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
        titleLabel.textColor = [UIColor whiteColor];
        titleLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:titleLabel];

        UILabel *authorLabel = [[UILabel alloc] initWithFrame:CGRectMake(14, 70, cardW - 28, 18)];
        authorLabel.text = @"Dev by Đức Duy (QiCutee)";
        authorLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        authorLabel.textColor = [UIColor systemCyanColor];
        authorLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:authorLabel];

        UILabel *bioLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 94, cardW - 20, 74)];
        bioLabel.text = @"• Hệ điều hành: Cú đêm chuyên nghiệp 🦉\n• Sở trường: Chọc ngoáy UI & đấu tủ điện ⚡\n• Trạng thái: Code bằng đam mê, fix bằng tâm linh 🤡";
        bioLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
        bioLabel.textColor = [UIColor colorWithWhite:0.92 alpha:1.0];
        bioLabel.numberOfLines = 3;
        bioLabel.adjustsFontSizeToFitWidth = YES;
        bioLabel.minimumScaleFactor = 0.8;
        bioLabel.textAlignment = NSTextAlignmentCenter;
        [card addSubview:bioLabel];

        UILabel *hintLabel = [[UILabel alloc] initWithFrame:CGRectMake(14, 174, cardW - 28, 16)];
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

#pragma mark - Render hình nền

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
    [self applyTransparentStickerTrayInView:chatContainer];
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
    if (self.currentChatContainer) [self applyBackgroundToChatView:self.currentChatContainer];
    if (self.currentInboxContainer) [self applyBackgroundToInboxView:self.currentInboxContainer];
}

#pragma mark - Menu Messenger BG Plus

- (BGPlusRow *)makeSwitch:(NSString *)title sub:(NSString *)sub sym:(NSString *)sym key:(NSString *)key def:(BOOL)def {
    BGPlusRow *r = [BGPlusRow new];
    r.title = title; r.subtitle = sub; r.symbol = sym; r.kind = 0; r.key = key; r.defaultBool = def;
    return r;
}

- (BGPlusRow *)makeSlider:(NSString *)title sub:(NSString *)sub sym:(NSString *)sym key:(NSString *)key min:(float)min max:(float)max def:(float)def fmt:(NSString *(^)(float))fmt {
    BGPlusRow *r = [BGPlusRow new];
    r.title = title; r.subtitle = sub; r.symbol = sym; r.kind = 1; r.key = key;
    r.minVal = min; r.maxVal = max; r.defaultFloat = def; r.formatVal = fmt;
    return r;
}

- (BGPlusRow *)makeAction:(NSString *)title sub:(NSString *)sub sym:(NSString *)sym dest:(BOOL)dest block:(void (^)(UIViewController *))block {
    BGPlusRow *r = [BGPlusRow new];
    r.title = title; r.subtitle = sub; r.symbol = sym; r.kind = 2; r.destructive = dest; r.actionBlock = block;
    return r;
}

- (void)showSettingsMenu {
    UIViewController *topVC = [self topMostViewController];
    if (!topVC) return;

    __weak typeof(self) weakSelf = self;

    BGPlusGroup *bgGroup = [BGPlusGroup new];
    bgGroup.header = @"Hình nền & Hiển thị";
    bgGroup.footer = @"Chủ đề xanh mặc định nếu bị 4 góc đen có thể đổi chủ đề khác.";
    bgGroup.rows = @[
        [self makeAction:@"Chọn ảnh nền từ Thư viện"
                     sub:([self hasCustomBackground] ? @"Đã có ảnh nền — chạm để đổi ảnh mới" : @"Chưa chọn ảnh nền")
                     sym:@"photo.on.rectangle"
                    dest:NO
                   block:^(UIViewController *hostVC) {
            [hostVC dismissViewControllerAnimated:YES completion:^{
                PHPickerConfiguration *cfg = [[PHPickerConfiguration alloc] init];
                cfg.selectionLimit = 1;
                cfg.filter = [PHPickerFilter imagesFilter];
                PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:cfg];
                picker.delegate = weakSelf;
                [[weakSelf topMostViewController] presentViewController:picker animated:YES completion:nil];
            }];
        }],
        [self makeSwitch:@"Hiện ở màn hình chính"
                     sub:@"Hiển thị ảnh nền ở danh sách đoạn chat"
                     sym:@"rectangle.on.rectangle"
                     key:@"BGPlus_ShowOnInbox"
                     def:NO],
        [self makeSlider:@"Độ nét nền"
                     sub:@"Kéo để đổi mức độ nét/mờ của ảnh nền"
                     sym:@"sparkles.tv"
                     key:@"BGPlus_ClarityValue"
                     min:0.0f
                     max:1.0f
                     def:[self clarityValue]
                     fmt:^NSString *(float v) { return [weakSelf qualityDescriptionForClarity:v]; }],
        [self makeSlider:@"Độ tối nền (Dim)"
                     sub:@"Làm tối nền để chữ dễ nhìn hơn"
                     sym:@"circle.lefthalf.filled"
                     key:@"BGPlus_DimAlpha"
                     min:0.0f
                     max:0.85f
                     def:[self dimAlpha]
                     fmt:^NSString *(float v) { return [NSString stringWithFormat:@"%d%%", (int)round(v * 100)]; }],
        [self makeSwitch:@"Trong suốt khay Sticker / GIPHY"
                     sub:@"Giảm nền trắng đục che mất ảnh nền"
                     sym:@"face.smiling"
                     key:@"BGPlus_ClearSticker"
                     def:YES],
        [self makeAction:@"Xóa hình nền hiện tại"
                     sub:@"Xóa file ảnh nền khỏi bộ nhớ"
                     sym:@"trash"
                    dest:YES
                   block:^(UIViewController *hostVC) {
            [[NSFileManager defaultManager] removeItemAtPath:[weakSelf savedImagePath] error:nil];
            [weakSelf refreshAllBackgrounds];
            if ([hostVC isKindOfClass:[BGPlusSettingsVC class]]) {
                [((BGPlusSettingsVC *)hostVC).tableView reloadData];
            }
        }]
    ];

    BGPlusGroup *privacyGroup = [BGPlusGroup new];
    privacyGroup.header = @"Quyền riêng tư (Ưu tiên)";
    privacyGroup.rows = @[
        [self makeSwitch:@"Chống xem ảnh 1 lần" sub:@"Giữ lại ảnh / chặn tự hủy khi mở" sym:@"eye.slash" key:@"BGPlus_AntiViewOnce" def:NO],
        [self makeSwitch:@"Chống tin nhắn thu hồi" sub:@"Giữ lại nội dung tin nhắn đã thu hồi" sym:@"arrow.uturn.backward.circle" key:@"BGPlus_AntiRecall" def:NO],
        [self makeSwitch:@"Chống người ta biết đã đọc" sub:@"Chặn gửi xác nhận đã xem tin nhắn" sym:@"checkmark.message" key:@"BGPlus_NoRead" def:NO],
        [self makeSwitch:@"Tắt trạng thái đang gõ" sub:@"Không gửi tín hiệu đang gõ phím" sym:@"keyboard" key:@"BGPlus_NoTyping" def:NO]
    ];

    BGPlusGroup *extraGroup = [BGPlusGroup new];
    extraGroup.header = @"Âm thanh, Cuộc gọi, Stories & Điều hướng";
    extraGroup.footer = @"Liquid Glass tự lùi về kính mờ thường nếu thiết bị/SDK chưa hỗ trợ.";
    extraGroup.rows = @[
        [self makeSwitch:@"Custom âm thanh chuông & thông báo" sub:@"Tùy chỉnh nhạc chuông và âm thông báo Mess" sym:@"speaker.wave.3" key:@"BGPlus_CustomSound" def:NO],
        [self makeSwitch:@"Thu âm cuộc gọi" sub:@"Bật ghi âm cuộc gọi trong Messenger" sym:@"record.circle" key:@"BGPlus_CallRecord" def:NO],
        [self makeSwitch:@"Tính năng mở rộng cho Stories" sub:@"Bật các tùy chọn riêng cho Stories" sym:@"play.circle" key:@"BGPlus_StoriesPlus" def:NO],
        [self makeSwitch:@"Custom điều hướng (Ẩn / Hiện)" sub:@"Tùy chỉnh hiển thị các mục điều hướng" sym:@"slider.horizontal.3" key:@"BGPlus_CustomNav" def:NO],
        [self makeSwitch:@"Hiện điều hướng Liquid Glass" sub:@"Áp dụng hiệu ứng kính Liquid Glass khi khả dụng" sym:@"square.stack.3d.up" key:@"BGPlus_LiquidGlass" def:NO],
        [self makeSwitch:@"Hiện popup chào khi mở app" sub:@"Hiển thị thẻ giới thiệu lúc khởi động" sym:@"bell.badge" key:@"BGPlus_ShowToast" def:YES],
        [self makeAction:@"Đặt lại toàn bộ cấu hình"
                     sub:@"Khôi phục mọi thiết lập về mặc định"
                     sym:@"arrow.counterclockwise"
                    dest:YES
                   block:^(UIViewController *hostVC) {
            UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Đặt lại Messenger BG Plus?"
                                                                       message:@"Toàn bộ tùy chỉnh sẽ quay về mặc định."
                                                                preferredStyle:UIAlertControllerStyleAlert];
            [ac addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
            [ac addAction:[UIAlertAction actionWithTitle:@"Đặt lại" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                [weakSelf resetAllSettings];
                if ([hostVC isKindOfClass:[BGPlusSettingsVC class]]) {
                    [((BGPlusSettingsVC *)hostVC).tableView reloadData];
                }
            }]];
            [hostVC presentViewController:ac animated:YES completion:nil];
        }]
    ];

    BGPlusSettingsVC *settingsVC = [BGPlusSettingsVC new];
    settingsVC.groups = @[bgGroup, privacyGroup, extraGroup];
    settingsVC.onChanged = ^{
        [weakSelf refreshAllBackgrounds];
    };

    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [topVC presentViewController:nav animated:YES completion:nil];
}

#pragma mark - PHPicker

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