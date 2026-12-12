#import "BGHelper.h"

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

static BOOL isChatScrollView(UIScrollView *scrollView) {
    if (scrollView.bounds.size.width < 280 || scrollView.bounds.size.height < 300) {
        return NO;
    }

    UIResponder *responder = scrollView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)responder;
            NSString *vcName = NSStringFromClass([vc class]);
            if ([vcName containsString:@"Inbox"] ||
                [vcName containsString:@"ThreadList"] ||
                [vcName containsString:@"People"] ||
                [vcName containsString:@"Montage"] ||
                [vcName containsString:@"Story"] ||
                [vcName containsString:@"Settings"] ||
                [vcName containsString:@"MeTab"]) {
                return NO;
            }
            if ([vcName containsString:@"Thread"] ||
                [vcName containsString:@"Message"] ||
                [vcName containsString:@"Chat"] ||
                (vc.navigationController && vc.navigationController.viewControllers.count > 1)) {
                return YES;
            }
        }
        responder = [responder nextResponder];
    }
    return NO;
}

static BOOL isInboxScrollView(UIScrollView *scrollView) {
    if (scrollView.bounds.size.width < 280 || scrollView.bounds.size.height < 350) {
        return NO;
    }

    UIResponder *responder = scrollView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)responder;
            NSString *vcName = NSStringFromClass([vc class]);
            if ([vcName containsString:@"Settings"] || [vcName containsString:@"MeTab"] || [vcName containsString:@"Profile"]) {
                return NO;
            }
            if ([vcName containsString:@"Inbox"] ||
                [vcName containsString:@"ThreadList"] ||
                [vcName containsString:@"MainTab"]) {
                return YES;
            }
            if (vc.tabBarController && (!vc.navigationController || vc.navigationController.viewControllers.firstObject == vc)) {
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
        bgButton.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.25];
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
        return;
    }

    if (isInboxScrollView(self)) {
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            UIView *targetContainer = self.superview ? self.superview : self;
            targetContainer.backgroundColor = [UIColor clearColor];
            if (targetContainer.superview) targetContainer.superview.backgroundColor = [UIColor clearColor];
            [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
        } else {
            [[self.superview viewWithTag:998880] removeFromSuperview];
            [[self viewWithTag:998880] removeFromSuperview];
        }
    }
}
%end

%hook UITableViewCell
- (void)layoutSubviews {
    %orig;
    if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
        UIView *parent = self.superview;
        while (parent && ![parent isKindOfClass:[UITableView class]]) {
            parent = parent.superview;
        }
        if ([parent isKindOfClass:[UITableView class]] && isInboxScrollView((UITableView *)parent)) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
        }
    }
}
%end

%hook UICollectionView
- (void)layoutSubviews {
    %orig;
    if (isChatScrollView(self)) {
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
    }
    else if (isInboxScrollView(self)) {
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            UIView *targetContainer = self.superview ? self.superview : self;
            targetContainer.backgroundColor = [UIColor clearColor];
            if (targetContainer.superview) targetContainer.superview.backgroundColor = [UIColor clearColor];
            [[BGHelper sharedInstance] applyBackgroundToInboxView:targetContainer];
        } else {
            [[self.superview viewWithTag:998880] removeFromSuperview];
            [[self viewWithTag:998880] removeFromSuperview];
        }
    }
}
%end

%hook UICollectionViewCell
- (void)layoutSubviews {
    %orig;
    if ([[BGHelper sharedInstance] hasCustomBackground] && [self.superview isKindOfClass:[UICollectionView class]]) {
        UICollectionView *cv = (UICollectionView *)self.superview;
        if (isChatScrollView(cv)) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
            [[BGHelper sharedInstance] fixChatBubblesInView:self.contentView];
        } else if (isInboxScrollView(cv) && [[BGHelper sharedInstance] showOnInboxEnabled]) {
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