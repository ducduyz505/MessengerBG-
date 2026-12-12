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

// 1. Vùng hiển thị tin nhắn trong cuộc trò chuyện
static BOOL isChatMessageCollectionView(UICollectionView *collectionView) {
    if (collectionView.bounds.size.width < 280 || collectionView.bounds.size.height < 300) {
        return NO;
    }

    UIResponder *responder = collectionView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)responder;
            NSString *vcName = NSStringFromClass([vc class]);
            if ([vcName containsString:@"Inbox"] ||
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

// 2. Vùng danh sách Đoạn chat ở màn hình chính
static BOOL isInboxCollectionView(UICollectionView *collectionView) {
    if (collectionView.bounds.size.width < 280 || collectionView.bounds.size.height < 350) {
        return NO;
    }

    UIResponder *responder = collectionView;
    while (responder) {
        if ([responder isKindOfClass:[UIViewController class]]) {
            UIViewController *vc = (UIViewController *)responder;
            NSString *vcName = NSStringFromClass([vc class]);
            if ([vcName containsString:@"Inbox"] ||
                [vcName containsString:@"ThreadList"] ||
                [vcName containsString:@"MainTab"]) {
                return YES;
            }
            // Nếu là màn hình gốc đầu tiên của NavigationController (không phải màn hình chat con)
            if (vc.navigationController && vc.navigationController.viewControllers.firstObject == vc &&
                ![vcName containsString:@"Settings"] && ![vcName containsString:@"MeTab"]) {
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
    }
}
%end

%hook UICollectionView
- (void)layoutSubviews {
    %orig;
    // Xử lý khung chat bên trong
    if (isChatMessageCollectionView(self)) {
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
    // Xử lý màn hình chính (Đoạn chat) khi công tắc gạt ON
    else if (isInboxCollectionView(self)) {
        if ([[BGHelper sharedInstance] hasCustomBackground] && [[BGHelper sharedInstance] showOnInboxEnabled]) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
            if (self.superview) {
                self.superview.backgroundColor = [UIColor clearColor];
                [[BGHelper sharedInstance] applyBackgroundToInboxView:self.superview];
            }
        } else {
            [[self.superview viewWithTag:998880] removeFromSuperview];
        }
    }
}
%end

%hook UICollectionViewCell
- (void)layoutSubviews {
    %orig;
    if ([[BGHelper sharedInstance] hasCustomBackground] && [self.superview isKindOfClass:[UICollectionView class]]) {
        UICollectionView *cv = (UICollectionView *)self.superview;
        if (isChatMessageCollectionView(cv) || (isInboxCollectionView(cv) && [[BGHelper sharedInstance] showOnInboxEnabled])) {
            self.backgroundColor = [UIColor clearColor];
            self.contentView.backgroundColor = [UIColor clearColor];
        }
    }
}
%end