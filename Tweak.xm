#import <UIKit/UIKit.h>
#import <PhotosUI/PhotosUI.h>

@interface BGHelper : NSObject <PHPickerViewControllerDelegate>
+ (instancetype)sharedInstance;
- (void)showSettingsMenu;
- (void)applyBackgroundToWindow:(UIWindow *)window;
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

- (CGFloat)dimAlpha {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"BG_DimAlpha"] ? [defaults floatForKey:@"BG_DimAlpha"] : 0.35;
}

- (CGFloat)blurAlpha {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"BG_BlurAlpha"] ? [defaults floatForKey:@"BG_BlurAlpha"] : 0.0;
}

- (UIWindow *)activeWindow {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *w in windowScene.windows) {
                if (w.isKeyWindow) return w;
            }
        }
    }
    return nil;
}

// Làm trong suốt các lớp nền đặc che mất hình nền
- (void)makeViewsTransparent:(UIView *)view depth:(int)depth {
    if (depth > 8) return;
    for (UIView *sub in view.subviews) {
        if (sub.tag == 998877) continue;
        if (sub.backgroundColor && sub.backgroundColor != [UIColor clearColor]) {
            CGFloat r, g, b, a;
            if ([sub.backgroundColor getRed:&r green:&g blue:&b alpha:&a]) {
                if ((r > 0.9 && g > 0.9 && b > 0.9) || (r < 0.15 && g < 0.15 && b < 0.15)) {
                    sub.backgroundColor = [UIColor clearColor];
                }
            }
        }
        [self makeViewsTransparent:sub depth:depth + 1];
    }
}

// Áp dụng hình nền, độ tối và độ mờ lên cửa sổ chính
- (void)applyBackgroundToWindow:(UIWindow *)window {
    if (!window) return;
    UIImageView *bgView = (UIImageView *)[window viewWithTag:998877];
    NSString *path = [self savedImagePath];

    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [bgView removeFromSuperview];
        return;
    }

    UIImage *img = [UIImage imageWithContentsOfFile:path];
    if (!bgView) {
        bgView = [[UIImageView alloc] initWithFrame:window.bounds];
        bgView.tag = 998877;
        bgView.contentMode = UIViewContentModeScaleAspectFill;
        bgView.clipsToBounds = YES;
        bgView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        // Lớp phủ làm mờ (Blur)
        UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
        blurView.tag = 998878;
        blurView.frame = bgView.bounds;
        blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:blurView];

        // Lớp phủ làm tối (Dim)
        UIView *dimView = [[UIView alloc] initWithFrame:bgView.bounds];
        dimView.tag = 998879;
        dimView.backgroundColor = [UIColor blackColor];
        dimView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:dimView];

        [window insertSubview:bgView atIndex:0];
    }

    bgView.image = img;
    UIVisualEffectView *blurView = (UIVisualEffectView *)[bgView viewWithTag:998878];
    UIView *dimView = [bgView viewWithTag:998879];
    blurView.alpha = [self blurAlpha];
    dimView.alpha = [self dimAlpha];

    [self makeViewsTransparent:window depth:0];
}

// Bảng điều khiển tinh chỉnh (Có thanh trượt + Dấu ấn tác giả)
- (void)showSettingsMenu {
    UIWindow *window = [self activeWindow];
    UIViewController *rootVC = window.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"MessengerBG v1.0"
                                                                   message:@"Developed by Đức Duy (QiCutee)\n\n\n\n\n"
                                                            preferredStyle:UIAlertControllerStyleAlert];

    // Thanh trượt chỉnh độ tối (Dim)
    UILabel *dimLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 68, 230, 18)];
    dimLabel.text = @"Độ tối nền (Dim):";
    dimLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:dimLabel];

    UISlider *dimSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 88, 230, 25)];
    dimSlider.minimumValue = 0.0;
    dimSlider.maximumValue = 0.85;
    dimSlider.value = [self dimAlpha];
    [dimSlider addTarget:self action:@selector(dimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:dimSlider];

    // Thanh trượt chỉnh độ mờ (Blur)
    UILabel *blurLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 118, 230, 18)];
    blurLabel.text = @"Độ mờ kính (Blur):";
    blurLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:blurLabel];

    UISlider *blurSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 138, 230, 25)];
    blurSlider.minimumValue = 0.0;
    blurSlider.maximumValue = 1.0;
    blurSlider.value = [self blurAlpha];
    [blurSlider addTarget:self action:@selector(blurSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:blurSlider];

    // Nút chọn ảnh
    [alert addAction:[UIAlertAction actionWithTitle:@"Chọn ảnh từ Thư viện" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
        config.selectionLimit = 1;
        config.filter = [PHPickerFilter imagesFilter];
        PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
        picker.delegate = self;
        [rootVC presentViewController:picker animated:YES completion:nil];
    }]];

    // Nút xóa ảnh
    [alert addAction:[UIAlertAction actionWithTitle:@"Xóa hình nền" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [[NSFileManager defaultManager] removeItemAtPath:[self savedImagePath] error:nil];
        [self applyBackgroundToWindow:window];
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Xong" style:UIAlertActionStyleCancel handler:nil]];
    [rootVC presentViewController:alert animated:YES completion:nil];
}

- (void)dimSliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_DimAlpha"];
    [self applyBackgroundToWindow:[self activeWindow]];
}

- (void)blurSliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"BG_BlurAlpha"];
    [self applyBackgroundToWindow:[self activeWindow]];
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
                    [self applyBackgroundToWindow:[self activeWindow]];
                });
            }
        }];
    }
}
@end

// Nhận diện trang Cài đặt Messenger để chèn nút
static BOOL isMessengerSettingsTable(UITableView *tableView) {
    UIResponder *responder = tableView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            NSString *vcName = NSStringFromClass([responder class]);
            if ([vcName containsString:@"Settings"] || [vcName containsString:@"MeTab"] || [vcName containsString:@"Profile"]) {
                return YES;
            }
        }
        responder = [responder nextResponder];
    }
    return NO;
}

%hook UITableView
- (void)layoutSubviews {
    %orig;
    if (isMessengerSettingsTable(self) && !self.tableHeaderView) {
        UIView *headerContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, 64)];
        headerContainer.backgroundColor = [UIColor clearColor];

        UIButton *bgButton = [UIButton buttonWithType:UIButtonTypeSystem];
        bgButton.frame = CGRectMake(16, 10, self.bounds.size.width - 32, 44);
        bgButton.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
        bgButton.layer.cornerRadius = 12;
        bgButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        bgButton.contentEdgeInsets = UIEdgeInsetsMake(0, 16, 0, 16);

        [bgButton setImage:[UIImage systemImageNamed:@"photo.on.rectangle.angled"] forState:UIControlStateNormal];
        [bgButton setTitle:@"  Hình nền Messenger (Đức Duy)" forState:UIControlStateNormal];
        bgButton.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        bgButton.tintColor = [UIColor systemBlueColor];

        [bgButton addTarget:[BGHelper sharedInstance] action:@selector(showSettingsMenu) forControlEvents:UIControlEventTouchUpInside];
        [headerContainer addSubview:bgButton];
        self.tableHeaderView = headerContainer;
    }
}
%end

%hook UIWindow
- (void)layoutSubviews {
    %orig;
    if (self.isKeyWindow) {
        [[BGHelper sharedInstance] applyBackgroundToWindow:self];
    }
}
%end