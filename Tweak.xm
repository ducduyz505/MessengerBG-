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

%hook UIView
- (void)setBackgroundColor:(UIColor *)backgroundColor {
    if ([[BGHelper sharedInstance] hasCustomBackground] &&
        self.tag != 998877 && self.tag != 998878 && self.tag != 998879 &&
        ![self isKindOfClass:[UIButton class]] &&
        ![self isKindOfClass:[UIImageView class]] &&
        ![self isKindOfClass:[UITextField class]] &&
        ![self isKindOfClass:[UITextView class]] &&
        ![self isKindOfClass:[UISwitch class]] &&
        ![self isKindOfClass:[UISlider class]]) {
        
        if ([[BGHelper sharedInstance] isOpaqueSystemOrBWColor:backgroundColor]) {
            %orig([UIColor clearColor]);
            return;
        }
    }
    %orig;
}
%end

%hook UITableView
- (void)layoutSubviews {
    %orig;
    if ([[BGHelper sharedInstance] hasCustomBackground]) {
        self.backgroundColor = [UIColor clearColor];
        self.backgroundView = nil;
    }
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
    if ([[BGHelper sharedInstance] hasCustomBackground]) {
        self.backgroundColor = [UIColor clearColor];
        self.backgroundView = nil;
    }
}
%end

%hook UIViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if ([[BGHelper sharedInstance] hasCustomBackground]) {
        [[BGHelper sharedInstance] applyBackgroundToWindow:self.view.window];
    }
}
%end

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    [[BGHelper sharedInstance] applyBackgroundToWindow:self];
}
- (void)layoutSubviews {
    %orig;
    if (self.isKeyWindow) {
        [[BGHelper sharedInstance] applyBackgroundToWindow:self];
    }
}
%end