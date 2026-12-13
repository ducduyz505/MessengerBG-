#import "BGHelper.h"
#import <objc/runtime.h>

static BOOL bgIsSettingsTable(UITableView *tableView) {
    UIResponder *r = tableView;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            NSString *cls = NSStringFromClass([r class]);
            if ([cls containsString:@"Settings"] || [cls containsString:@"MeTab"] || [cls containsString:@"Profile"]) {
                return YES;
            }
        }
        r = [r nextResponder];
    }
    return NO;
}

static BOOL bgIsChatCollectionView(UICollectionView *cv) {
    if (cv.bounds.size.width < 280 || cv.bounds.size.height < 300) return NO;
    UIResponder *r = cv;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)r;
            NSString *cls = NSStringFromClass([vc class]);
            if ([cls containsString:@"Inbox"] ||
                [cls containsString:@"ThreadList"] ||
                [cls containsString:@"People"] ||
                [cls containsString:@"Montage"] ||
                [cls containsString:@"Story"] ||
                [cls containsString:@"Settings"] ||
                [cls containsString:@"MeTab"]) {
                return NO;
            }
            if ([cls containsString:@"Thread"] ||
                [cls containsString:@"Message"] ||
                [cls containsString:@"Chat"] ||
                (vc.navigationController && vc.navigationController.viewControllers.count > 1)) {
                return YES;
            }
        }
        r = [r nextResponder];
    }
    return NO;
}

static BOOL bgIsInboxScrollView(UIScrollView *sv) {
    if (sv.bounds.size.width < 280 || sv.bounds.size.height < 350) return NO;
    UIResponder *r = sv;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)r;
            NSString *cls = NSStringFromClass([vc class]);
            if ([cls containsString:@"Settings"] || [cls containsString:@"MeTab"] || [cls containsString:@"Profile"]) {
                return NO;
            }
            if ([cls containsString:@"Inbox"] ||
                [cls containsString:@"ThreadList"] ||
                [cls containsString:@"MainTab"]) {
                return YES;
            }
            if (vc.tabBarController && (!vc.navigationController || vc.navigationController.viewControllers.firstObject == vc)) {
                return YES;
            }
        }
        r = [r nextResponder];
    }
    return NO;
}

static BOOL bgIsStickerOrComposerView(UIView *view) {
    NSString *cls = NSStringFromClass([view class]);
    return ([cls containsString:@"Sticker"] ||
            [cls containsString:@"Emoji"] ||
            [cls containsString:@"Composer"] ||
            [cls containsString:@"InputBar"] ||
            [cls containsString:@"MediaTray"]);
}

// Helper hook an toàn cho các selector đặc thù của Messenger theo từng bản
static void bgSafeBlockVoidSelector(Class cls, SEL sel, BOOL (^shouldBlock)(void)) {
    if (!cls || !sel) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    IMP origIMP = method_getImplementation(m);
    const char *types = method_getTypeEncoding(m);
    IMP newIMP = imp_implementationWithBlock(^(id self) {
        if (shouldBlock && shouldBlock()) return;
        ((void (*)(id, SEL))origIMP)(self, sel);
    });
    method_setImplementation(m, newIMP);
    (void)types;
}

%hook UIViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    [[BGHelper sharedInstance] applyLiquidGlassNavIfAvailable:self];
}
%end

%hook UITableView
- (void)layoutSubviews {
    %orig;

    if (bgIsSettingsTable(self) && !self.tableHeaderView && self.bounds.size.width > 40) {
        UIView *headerContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, 64)];
        headerContainer.backgroundColor = [UIColor clearColor];

        UIButton *bgButton = [UIButton buttonWithType:UIButtonTypeSystem];
        bgButton.frame = CGRectMake(16, 10, self.bounds.size.width - 32, 44);
        bgButton.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.22];
        bgButton.layer.cornerRadius = 12;
        bgButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        bgButton.contentEdgeInsets = UIEdgeInsetsMake(0, 16, 0, 16);

        if (@available(iOS 13.0, *)) {
            [bgButton setImage:[UIImage systemImageNamed:@"photo.on.rectangle.angled"] forState:UIControlStateNormal];
        }
        [bgButton setTitle:@"  Messenger BG Plus (Đức Duy)" forState:UIControlStateNormal];
        bgButton.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        bgButton.tintColor = [UIColor systemBlueColor];

        [bgButton addTarget:[BGHelper sharedInstance] action:@selector(showSettingsMenu) forControlEvents:UIControlEventTouchUpInside];
        [headerContainer addSubview:bgButton];
        self.tableHeaderView = headerContainer;
        return;
    }

    if (bgIsInboxScrollView(self)) {
        UIView *targetContainer = self.superview ? self.superview : self;
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            targetContainer.backgroundColor = [UIColor clearColor];
        }
        [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
    }
}
%end

%hook UICollectionView
- (void)layoutSubviews {
    %orig;

    if (bgIsChatCollectionView(self)) {
        if ([[BGHelper sharedInstance] hasCustomBackground]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            if (self.superview) {
                self.superview.backgroundColor = [UIColor clearColor];
            }
        }
        if (self.superview) {
            [[BGHelper sharedInstance] applyBackgroundToChatView:self.superview];
        }
    } else if (bgIsInboxScrollView(self)) {
        UIView *targetContainer = self.superview ? self.superview : self;
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            targetContainer.backgroundColor = [UIColor clearColor];
        }
        [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
    }
}
%end

%hook UICollectionViewCell
- (void)layoutSubviews {
    %orig;
    if (![[BGHelper sharedInstance] hasCustomBackground]) return;
    if ([self.superview isKindOfClass:[UICollectionView class]]) {
        UICollectionView *cv = (UICollectionView *)self.superview;
        if (bgIsChatCollectionView(cv)) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
            [[BGHelper sharedInstance] styleChatBubblesInView:self.contentView];
        } else if (bgIsInboxScrollView(cv) && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
        }
    }
}
%end

%hook UIView
- (void)didMoveToWindow {
    %orig;
    if (!self.window) return;
    if ([[BGHelper sharedInstance] hasCustomBackground] &&
        [[BGHelper sharedInstance] transparentStickerAndInputEnabled] &&
        bgIsStickerOrComposerView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
    }
}
%end

%ctor {
    // Khởi tạo an toàn sau khi runtime sẵn sàng; nếu tên class/selector không khớp bản app thì bỏ qua không làm văng
    (void)bgSafeBlockVoidSelector;
}