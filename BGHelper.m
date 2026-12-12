#import "BGHelper.h"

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

- (BOOL)isOpaqueSystemOrBWColor:(UIColor *)color {
    if (!color || color == [UIColor clearColor]) return NO;
    
    CGColorRef cgColor = color.CGColor;
    CGFloat alpha = CGColorGetAlpha(cgColor);
    if (alpha < 0.85) return NO;

    CGFloat r = 0, g = 0, b = 0, a = 0;
    if ([color getRed:&r green:&g blue:&b alpha:&a]) {
        BOOL isWhite = (r > 0.88 && g > 0.88 && b > 0.88);
        BOOL isBlack = (r < 0.16 && g < 0.16 && b < 0.16);
        return (isWhite || isBlack);
    }

    CGFloat w = 0;
    if ([color getWhite:&w alpha:&a]) {
        return (w > 0.88 || w < 0.16);
    }

    return NO;
}

- (void)makeViewsTransparent:(UIView *)view depth:(int)depth {
    if (!view || depth > 25) return;
    if (view.tag == 998877 || view.tag == 998878 || view.tag == 998879) return;

    if (![view isKindOfClass:[UIButton class]] &&
        ![view isKindOfClass:[UIImageView class]] &&
        ![view isKindOfClass:[UITextField class]] &&
        ![view isKindOfClass:[UITextView class]] &&
        ![view isKindOfClass:[UISwitch class]] &&
        ![view isKindOfClass:[UISlider class]]) {
        
        if ([self isOpaqueSystemOrBWColor:view.backgroundColor]) {
            view.backgroundColor = [UIColor clearColor];
        }
    }

    for (UIView *sub in view.subviews) {
        [self makeViewsTransparent:sub depth:depth + 1];
    }
}

- (void)applyBackgroundToWindow:(UIWindow *)window {
    if (!window) window = [self activeWindow];
    if (!window) return;

    UIImageView *bgView = (UIImageView *)[window viewWithTag:998877];
    NSString *path = [self savedImagePath];

    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [bgView removeFromSuperview];
        return;
    }

    UIImage *img = [UIImage imageWithContentsOfFile:path];
    if (!img) return;

    if (!bgView) {
        bgView = [[UIImageView alloc] initWithFrame:window.bounds];
        bgView.tag = 998877;
        bgView.contentMode = UIViewContentModeScaleAspectFill;
        bgView.clipsToBounds = YES;
        bgView.userInteractionEnabled = NO;
        bgView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
        blurView.tag = 998878;
        blurView.frame = bgView.bounds;
        blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:blurView];

        UIView *dimView = [[UIView alloc] initWithFrame:bgView.bounds];
        dimView.tag = 998879;
        dimView.backgroundColor = [UIColor blackColor];
        dimView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [bgView addSubview:dimView];

        [window insertSubview:bgView atIndex:0];
    } else {
        [window sendSubviewToBack:bgView];
    }

    bgView.frame = window.bounds;
    bgView.image = img;

    UIVisualEffectView *blurView = (UIVisualEffectView *)[bgView viewWithTag:998878];
    UIView *dimView = [bgView viewWithTag:998879];
    blurView.alpha = [self blurAlpha];
    dimView.alpha = [self dimAlpha];

    window.backgroundColor = [UIColor clearColor];
    [self makeViewsTransparent:window depth:0];
}

- (void)showSettingsMenu {
    UIWindow *window = [self activeWindow];
    UIViewController *rootVC = window.rootViewController;
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@""
                                                                   message:@"\n\n\n\n\n\n"
                                                            preferredStyle:UIAlertControllerStyleAlert];

    NSMutableParagraphStyle *centerStyle = [[NSMutableParagraphStyle alloc] init];
    centerStyle.alignment = NSTextAlignmentCenter;

    NSAttributedString *attrTitle = [[NSAttributedString alloc] initWithString:@"MessengerBG v1.1"
                                                                    attributes:@{
        NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightBold],
        NSParagraphStyleAttributeName: centerStyle
    }];
    [alert setValue:attrTitle forKey:@"attributedTitle"];

    NSAttributedString *attrMessage = [[NSAttributedString alloc] initWithString:@"Developed by Đức Duy (QiCutee)\n\n\n\n\n"
                                                                      attributes:@{
        NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: [UIColor secondaryLabelColor],
        NSParagraphStyleAttributeName: centerStyle
    }];
    [alert setValue:attrMessage forKey:@"attributedMessage"];

    UILabel *dimLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 82, 230, 18)];
    dimLabel.text = @"Độ tối nền (Dim):";
    dimLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:dimLabel];

    UISlider *dimSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 102, 230, 25)];
    dimSlider.minimumValue = 0.0;
    dimSlider.maximumValue = 0.85;
    dimSlider.value = [self dimAlpha];
    [dimSlider addTarget:self action:@selector(dimSliderChanged:) forControlEvents:UIControlEventValueChanged];
    [alert.view addSubview:dimSlider];

    UILabel *blurLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 134, 230, 18)];
    blurLabel.text = @"Độ mờ kính (Blur):";
    blurLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [alert.view addSubview:blurLabel];

    UISlider *blurSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, 154, 230, 25)];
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