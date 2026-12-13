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

static BOOL bgIsStickerOrMediaTrayView(UIView *view) {
    if (!view) return NO;
    NSString *cls = NSStringFromClass([view class]);
    if ([cls containsString:@"Sticker"] ||
        [cls containsString:@"Emoji"] ||
        [cls containsString:@"Giphy"] ||
        [cls containsString:@"Avatar"] ||
        [cls containsString:@"Gif"] ||
        [cls containsString:@"Composer"] ||
        [cls containsString:@"InputBar"] ||
        [cls containsString:@"MediaTray"] ||
        [cls containsString:@"Tray"] ||
        [cls containsString:@"Picker"] ||
        [cls containsString:@"Drawer"] ||
        [cls containsString:@"Sheet"]) {
        return YES;
    }

    // Kiểm tra các khung/sheet nổi ở nửa dưới màn hình (GIPHY / Avatar / Nhãn dán AI)
    UIResponder *r = view;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) {
            NSString *vcCls = NSStringFromClass([r class]);
            if ([vcCls containsString:@"Sticker"] ||
                [vcCls containsString:@"Avatar"] ||
                [vcCls containsString:@"Giphy"] ||
                [vcCls containsString:@"Gif"] ||
                [vcCls containsString:@"Tray"] ||
                [vcCls containsString:@"Picker"]) {
                return YES;
            }
        }
        r = [r nextResponder];
    }
    return NO;
}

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
        [bgButton setTitle:@"  Messenger BG Plus v2.0 (Đức Duy)" forState:UIControlStateNormal];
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
    } else if ([[BGHelper sharedInstance] hasCustomBackground] &&
               [[BGHelper sharedInstance] transparentStickerAndInputEnabled] &&
               bgIsStickerOrMediaTrayView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.backgroundView = nil;
        self.opaque = NO;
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
    } else if ([[BGHelper sharedInstance] hasCustomBackground] &&
               [[BGHelper sharedInstance] transparentStickerAndInputEnabled] &&
               bgIsStickerOrMediaTrayView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.backgroundView = nil;
        self.opaque = NO;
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
        } else if ([[BGHelper sharedInstance] transparentStickerAndInputEnabled] && bgIsStickerOrMediaTrayView(cv)) {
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
        bgIsStickerOrMediaTrayView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
    }
}

- (void)didMoveToWindow {
    %orig;
    if (!self.window) return;
    if ([[BGHelper sharedInstance] hasCustomBackground] &&
        [[BGHelper sharedInstance] transparentStickerAndInputEnabled] &&
        bgIsStickerOrMediaTrayView(self)) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
    }
}
%end

%ctor {
}