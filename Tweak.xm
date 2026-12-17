
#import "BGHelper.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

#pragma mark - Configuration

static NSInteger const BGSettingsButtonTag = 998899;

#pragma mark - Class Detection

static NSString *BGClassName(id object) {
    if (!object) return @"";
    return NSStringFromClass([object class]).lowercaseString;
}

static BOOL BGContainsAny(NSString *value, NSArray<NSString *> *keywords) {
    for (NSString *word in keywords) {
        if ([value containsString:word]) return YES;
    }
    return NO;
}

static BOOL BGIsSettingsController(UIViewController *vc) {
    NSString *name = BGClassName(vc);

    return BGContainsAny(name, @[
        @"setting", @"profile", @"metatab",
        @"account", @"menu", @"more"
    ]);
}

static BOOL BGIsChatController(UIViewController *vc) {
    NSString *name = BGClassName(vc);

    return BGContainsAny(name, @[
        @"thread", @"conversation", @"chat", @"message"
    ]);
}

static BOOL BGIsInboxController(UIViewController *vc) {
    NSString *name = BGClassName(vc);

    return BGContainsAny(name, @[
        @"inbox", @"threadlist", @"conversationlist"
    ]);
}

static BOOL BGIsInputTray(UIView *view) {
    NSString *name = BGClassName(view);

    return BGContainsAny(name, @[
        @"sticker", @"composer", @"attachment",
        @"mediapicker", @"inputbar"
    ]);
}

static BOOL BGIsNavigationBar(UIView *view) {
    return [BGClassName(view) containsString:@"navigationbar"];
}

static BOOL BGIsTabBar(UIView *view) {
    return [BGClassName(view) containsString:@"tabbar"];
}

#pragma mark - Recursive View Search

static UITableView *BGFindTableView(UIView *root) {
    if (!root) return nil;

    if ([root isKindOfClass:UITableView.class]) {
        return (UITableView *)root;
    }

    for (UIView *child in root.subviews) {
        UITableView *found = BGFindTableView(child);
        if (found) return found;
    }

    return nil;
}

static UICollectionView *BGFindCollectionView(UIView *root) {
    if (!root) return nil;

    if ([root isKindOfClass:UICollectionView.class]) {
        return (UICollectionView *)root;
    }

    for (UIView *child in root.subviews) {
        UICollectionView *found = BGFindCollectionView(child);
        if (found) return found;
    }

    return nil;
}

#pragma mark - Settings Button

static void BGOpenSettingsMenu(id sender) {
    UIViewController *presenter = nil;

    if ([sender isKindOfClass:UIView.class]) {
        UIView *view = (UIView *)sender;
        UIResponder *responder = view;

        while (responder) {
            if ([responder isKindOfClass:UIViewController.class]) {
                presenter = (UIViewController *)responder;
                break;
            }
            responder = responder.nextResponder;
        }
    }

    if (!presenter) return;

    [[BGHelper sharedInstance] showSettingsMenu];
}

static void BGAddButtonToHeader(UIView *header, UIViewController *vc) {
    if (!header || [header viewWithTag:BGSettingsButtonTag]) return;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    button.tag = BGSettingsButtonTag;
    button.frame = CGRectMake(
        16, 12,
        MAX(0, header.bounds.size.width - 32),
        52
    );

    button.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    button.backgroundColor =
        [UIColor colorWithRed:0.075
                        green:0.075
                         blue:0.095
                        alpha:1.0];

    button.layer.cornerRadius = 15;
    button.layer.borderWidth = 1;
    button.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.08].CGColor;

    [button setTitle:@"  ⚙ Messenger BG Plus"
            forState:UIControlStateNormal];

    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    button.titleLabel.font =
        [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];

    button.contentHorizontalAlignment =
        UIControlContentHorizontalAlignmentLeft;

    [button addTarget:[BGHelper sharedInstance]
               action:@selector(showSettingsMenu)
     forControlEvents:UIControlEventTouchUpInside];

    [header addSubview:button];

    CGRect frame = header.frame;
    frame.size.height = MAX(frame.size.height, 76);
    header.frame = frame;
}

static void BGAddSettingsButton(UIViewController *vc) {
    if (!vc || !vc.isViewLoaded || !vc.view.window) return;
    if (!BGIsSettingsController(vc)) return;

    UITableView *table = BGFindTableView(vc.view);

    if (table) {
        UIView *header = table.tableHeaderView;

        if (!header) {
            header = [[UIView alloc]
                initWithFrame:CGRectMake(
                    0, 0, table.bounds.size.width, 76
                )];
        }

        BGAddButtonToHeader(header, vc);

        table.tableHeaderView = header;
        return;
    }

    UICollectionView *collection = BGFindCollectionView(vc.view);

    if (collection) {
        if ([collection viewWithTag:BGSettingsButtonTag]) return;

        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

        button.tag = BGSettingsButtonTag;
        button.frame = CGRectMake(
            16, 100,
            MAX(0, collection.bounds.size.width - 32),
            52
        );

        button.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        button.backgroundColor =
            [UIColor colorWithRed:0.075
                            green:0.075
                             blue:0.095
                            alpha:1.0];

        button.layer.cornerRadius = 15;

        [button setTitle:@"⚙ Messenger BG Plus"
                forState:UIControlStateNormal];

        [button setTitleColor:UIColor.whiteColor
                     forState:UIControlStateNormal];

        button.titleLabel.font =
            [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];

        [button addTarget:[BGHelper sharedInstance]
                   action:@selector(showSettingsMenu)
         forControlEvents:UIControlEventTouchUpInside];

        [vc.view addSubview:button];
    }
}

#pragma mark - Recursive View Scanner

static void BGScanViews(UIView *root, BOOL isChat, BOOL isInbox) {
    if (!root) return;

    BGHelper *helper = [BGHelper sharedInstance];

    if (helper.transparentStickerAndInputEnabled &&
        BGIsInputTray(root)) {

        root.backgroundColor = UIColor.clearColor;
        root.opaque = NO;
    }

    if (helper.liquidGlassNavEnabled && BGIsNavigationBar(root)) {
        [helper applyLiquidGlassToBarView:root isStory:NO];
    }

    if (helper.liquidGlassNavEnabled && BGIsTabBar(root)) {
        [helper applyLiquidGlassToBottomTabBar:root];
    }

    for (UIView *child in root.subviews) {
        BGScanViews(child, isChat, isInbox);
    }
}

#pragma mark - Main UI Handler

static void BGRefreshController(UIViewController *vc) {
    if (!vc || !vc.isViewLoaded || !vc.view.window) return;

    BGHelper *helper = [BGHelper sharedInstance];

    UIView *root = vc.view;

    BOOL isChat = BGIsChatController(vc);
    BOOL isInbox = BGIsInboxController(vc);

    if (isChat) {
        [helper applyBackgroundToChatView:root];

        if (helper.styledChatBubblesEnabled) {
            [helper styleChatBubblesInView:root];
        }
    }

    if (isInbox && helper.showOnInboxEnabled) {
        [helper applyBackgroundToInboxView:root];
    }

    BGScanViews(root, isChat, isInbox);

    BGAddSettingsButton(vc);

    if (helper.liquidGlassNavEnabled) {
        [helper applyLiquidGlassNavIfAvailable:vc];
    }
}

#pragma mark - UIViewController Hooks

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    BGRefreshController(self);
}

- (void)viewDidLayoutSubviews {
    %orig;
    BGRefreshController(self);
}

%end

#pragma mark - Collection View Hooks

%hook UICollectionView

- (void)layoutSubviews {
    %orig;

    NSString *name = BGClassName(self);

    if (BGContainsAny(name, @[
        @"thread", @"message", @"conversation", @"chat"
    ])) {
        BGHelper *helper = [BGHelper sharedInstance];

        [helper applyBackgroundToChatView:self];

        if (helper.styledChatBubblesEnabled) {
            [helper styleChatBubblesInView:self];
        }
    }
}

%end

#pragma mark - Input View Hooks

%hook UIView

- (void)didMoveToWindow {
    %orig;

    BGHelper *helper = [BGHelper sharedInstance];

    if (self.window &&
        helper.transparentStickerAndInputEnabled &&
        BGIsInputTray(self)) {

        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
    }
}

%end

#pragma mark - Startup

%ctor {
    @autoreleasepool {
        %init;
    }
}
