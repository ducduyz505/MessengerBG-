#import "BGHelper.h"

@interface BGHelper ()
@property (nonatomic, weak) UIView *currentChatContainer;
@property (nonatomic, weak) UIView *currentInboxContainer;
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
    return [defaults objectForKey:@"BG_DimAlpha"] ? [defaults floatForKey:@"BG_DimAlpha"] : 0.40;
}

- (CGFloat)blurAlpha {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"BG_BlurAlpha"] ? [defaults floatForKey:@"BG_BlurAlpha"] : 0.0;
}

- (UIWindow *)activeWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *w in windowScene.windows) {
                if (w.isKeyWindow) return w;
            }
            if (windowScene.windows.firstObject) return windowScene.windows.firstObject;
        }
    }
    return nil;
}

// Hàm dùng chung để dựng lớp ảnh nền + Blur + Dim vào đúng container chỉ định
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

// 1. Gắn ảnh nền vào khung cuộc trò chuyện (Luôn bật khi có ảnh)
- (void)applyBackgroundToChatView:(UIView *)chatContainer {
    if (!chatContainer) return;
    self.currentChatContainer = chatContainer;
    [self renderBackgroundIntoContainer:chatContainer withTag:998870];
}

// 2. Gắn ảnh nền vào màn hình chính (Chỉ bật khi công tắc gạt ON)
- (void)applyBackgroundToInboxView:(UIView *)inboxContainer {
    if (!inboxContainer) return;
    self.currentInboxContainer = inboxContainer;

    if (![self showOnInboxEnabled] || ![self hasCustomBackground]) {
        UIView *oldBg = [inboxContainer viewWithTag:998880];
        [oldBg removeFromSuperview];
        return;
    }

    [self renderBackgroundIntoContainer:inboxContainer withTag:998880];
}

- (void)refreshAllBackgrounds {
    if (self.currentChatContainer) {
        [self applyBackgroundToChatView:self.currentChatContainer];
    }
    if (self.currentInboxContainer) {
        [self applyBackgroundToInboxView:self.currentInboxContainer];
    }
}

- (void)showSettingsMenu {
    UIWindow *window = [self activeWindow];
    UIViewController *rootVC = window.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@""
                                                                   message:@"\n\n\n\n\n\n\n\n"
                                                            preferredStyle:UIAlertControllerStyleAlert];

    NSMutableParagraphStyle *centerStyle = [[NSMutableParagraphStyle alloc] init];
    centerStyle.alignment = NSTextAlignmentCenter;

    NSAttributedString *attrTitle = [[NSAttributedString alloc] initWithString:@"MessengerBG v1.4"
                                                                    attributes:@{
        NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightBold],
        NSParagraphStyleAttributeName: centerStyle
    }];
    [alert setValue:attrTitle forKey:@"attributedTitle"];

    NSAttributedString *attrMessage = [[NSAttributedString alloc] initWithString:@"Developed by Đức Duy (QiCutee)\n\n\n\n\n\n\n"
                                                                      attributes:@{
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: [UIColor secondaryLabelColor],
        NSParagraphStyleAttributeName: centerStyle
    }];
    [alert setValue:attrMessage forKey:@"attributedMessage"];

    // Công tắc gạt hiện ở màn hình danh sách Đoạn chat
    UILabel *inboxLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 82, 175, 28)];
    inboxLabel.text = @"Hiện ở màn hình chính:";
    inboxLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:inboxLabel];

    UISwitch *inboxSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(200, 80, 51, 31)];
    inboxSwitch.on = [self showOnInboxEnabled];
    [inboxSwitch addTarget:self action:@selector(inboxSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:inboxSwitch];

    // Thanh trượt độ tối
    UILabel *dimLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 120, 230, 18)];
    dimLabel.text = @"Độ tối nền (Dim):";
    dimLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:dimLabel];

    UISlider *dimSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 140, 230, 25)];
    dimSlider.minimumValue = 0.0;
    dimSlider.maximumValue = 0.85;
    dimSlider.value = [self dimAlpha];
    [dimSlider addTarget:self action:@selector(dimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:dimSlider];

    // Thanh trượt độ mờ
    UILabel *blurLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 172, 230, 18)];
    blurLabel.text = @"Độ mờ kính (Blur):";
    blurLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:blurLabel];

    UISlider *blurSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 192, 230, 25)];
    blurSlider.minimumValue = 0.0;
    blurSlider.maximumValue = 1.0;
    blurSlider.value = [self blurAlpha];
    [blurSlider addTarget:self action:@selector(blurSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:blurSlider];

    [alert addAction:[UIAlertAction actionWithTitle:@"Chọn ảnh từ Thư viện" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
        config.selectionLimit = 1;
        config.filter = [PHPickerFilter imagesFilter];
        PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
        picker.delegate = self;
        [rootVC presentViewController:picker animated:YES completion:nil];
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Xóa hình nền" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [[NSFileManager defaultManager] removeItemAtPath:[self savedImagePath] error:nil];
        [self refreshAllBackgrounds];
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Xong" style:UIAlertActionStyleCancel handler:nil]];
    [rootVC presentViewController:alert animated:YES completion:nil];
}

- (void)inboxSwitchChanged:(UISwitch *)sender {
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:@"BG_ShowOnInbox"];
    [self refreshAllBackgrounds];
}

- (void)dimSliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_DimAlpha"];
    [self refreshAllBackgrounds];
}

- (void)blurSliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_BlurAlpha"];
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