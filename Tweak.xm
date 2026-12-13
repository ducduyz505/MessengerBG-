#import "BGHelper.h"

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

%hook UITableView
- (void)layoutSubviews {
    %orig;

    if (bgIsSettingsTable(self) && !self.tableHeaderView && self.bounds.size.width > 40) {
        UIView *headerContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.bounds.size.width, 64)];
        headerContainer.backgroundColor = [UIColor clearColor];

        UIButton *bgButton = [UIButton buttonWithType:UIButtonTypeSystem];
        bgButton.frame = CGRectMake(16, 10, self.bounds.size.width - 32, 44);
        bgButton.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.25];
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
            [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
        } else {
            [[targetContainer viewWithTag:998880] removeFromSuperview];
            [[self viewWithTag:998880] removeFromSuperview];
        }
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
                [[BGHelper sharedInstance] applyBackgroundToChatView:self.superview];
            }
        } else {
            [[self.superview viewWithTag:998870] removeFromSuperview];
        }
    } else if (bgIsInboxScrollView(self)) {
        UIView *targetContainer = self.superview ? self.superview : self;
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            targetContainer.backgroundColor = [UIColor clearColor];
            [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
        } else {
            [[targetContainer viewWithTag:998880] removeFromSuperview];
            [[self viewWithTag:998880] removeFromSuperview];
        }
    }
}
%end

%hook UICollectionViewCell
- (void)layoutSubviews {
    %orig;
    if (![[BGHelper sharedInstance] hasCustomBackground]) return;
    if ([self.superview isKindOfClass:[UICollectionView class]]) {
        UICollectionView *cv = (UICollectionView *)self.superview;
        if (bgIsChatCollectionView(cv) || (bgIsInboxScrollView(cv) && [[BGHelper sharedInstance] showOnInboxEnabled])) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
        }
    }
}
%end

%ctor {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        [[BGHelper sharedInstance] showStartupToast];
    }];
}