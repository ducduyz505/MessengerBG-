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

static BOOL bgIsInsideMessageCell(UIView *view) {
    UIResponder *r = view;
    while (r) {
        if ([r isKindOfClass:[UICollectionViewCell class]] || [r isKindOfClass:[UITableViewCell class]]) {
            return YES;
        }
        r = [r nextResponder];
    }
    return NO;
}

static BOOL bgIsBottomTabBarView(UIView *view) {
    if (!view || !view.superview || bgIsInsideMessageCell(view)) return NO;
    if ([view isKindOfClass:[UITabBar class]]) return YES;

    CGFloat w = view.bounds.size.width;
    CGFloat h = view.bounds.size.height;
    CGFloat superH = view.superview.bounds.size.height;
    if (w < 240 || h < 42 || h > 125 || superH < 450) return NO;

    BOOL nearBottom = (CGRectGetMaxY(view.frame) >= superH - 60.0f);
    if (!nearBottom) return NO;

    NSString *cls = NSStringFromClass([view class]);
    if ([cls containsString:@"TabBar"] ||
        [cls containsString:@"BottomBar"] ||
        [cls containsString:@"MainTab"]) {
        return YES;
    }

    NSUInteger buttonLikeCount = 0;
    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UIControl class]] || [NSStringFromClass([sub class]) containsString:@"Tab"]) {
            buttonLikeCount++;
        }
    }
    return (buttonLikeCount >= 2);
}

static BOOL bgIsTargetBarForLiquidGlass(UIView *view, BOOL *outIsStory) {
    if (!view || !view.superview || bgIsInsideMessageCell(view)) return NO;
    CGFloat w = view.bounds.size.width;
    CGFloat h = view.bounds.size.height;
    CGFloat superH = view.superview.bounds.size.height;
    if (w < 240 || h < 36 || h > 95 || superH < 500) return NO;

    NSString *cls = NSStringFromClass([view class]);
    BOOL isStoryView = ([cls containsString:@"Story"] || [cls containsString:@"Montage"]);

    // Chỉ bắt các thanh bar rõ ràng (header/top bar/nav bar/story bar), bỏ qua mọi view linh tinh trong luồng chat
    BOOL explicitBarClass = ([cls containsString:@"NavigationBar"] ||
                             [cls containsString:@"TopBar"] ||
                             [cls containsString:@"HeaderView"] ||
                             isStoryView);
    if (!explicitBarClass) return NO;

    BOOL nearTop = (CGRectGetMinY(view.frame) <= 130.0f);
    if (!nearTop && !isStoryView) return NO;

    if (outIsStory) *outIsStory = isStoryView;
    return YES;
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
- (void)layoutSubviews {
    %orig;
    if (!self.window) return;

    if ([[BGHelper sharedInstance] hasCustomBackground] &&
        [[BGHelper sharedInstance] transparentStickerAndInputEnabled] &&
        bgIsStickerOrComposerView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
    }

    if (bgIsBottomTabBarView(self)) {
        [[BGHelper sharedInstance] applyLiquidGlassToBottomTabBar:self];
        return;
    }

    BOOL isStory = NO;
    if (bgIsTargetBarForLiquidGlass(self, &isStory)) {
        [[BGHelper sharedInstance] applyLiquidGlassToBarView:self isStory:isStory];
    }
}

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
}