
#import "BGHelper.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

#pragma mark - Configuration

static NSInteger const BGSettingsButtonTag = 998899;
static NSInteger const BGScanMarkerTag = 998898;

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
        @"setting", @"profile", @"metatab", @"account"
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
    NSString *name = BGClassName(view);

    return [name containsString:@"navigationbar"];
}

static BOOL BGIsTabBar(UIView *view) {
    NSString *name = BGClassName(view);

    return [name containsString:@"tabbar"];
}

#pragma mark - Settings Button

static void BGAddSettingsButton(UIViewController *vc) {
    if (!BGIsSettingsController(vc)) return;

    UITableView *table = nil;

    for (UIView *view in vc.view.subviews) {
        if ([view isKindOfClass:UITableView.class]) {
            table = (UITableView *)view;
            break;
        }
    }

    if (!table) return;

    UIView *header = table.tableHeaderView;

    if (!header) {
        header = [[UIView alloc]
            initWithFrame:CGRectMake(0, 0, table.bounds.size.width, 76)];

        table.tableHeaderView = header;
    }

    if ([header viewWithTag:BGSettingsButtonTag]) return;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    button.tag = BGSettingsButtonTag;
    button.frame = CGRectMake(
        16, 12,
        MAX(0, header.bounds.size.width - 32),
        52
    );

    button.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    button.backgroundColor =
        [UIColor colorWithRed:0.075 green:0.075 blue:0.095 alpha:1.0];

    button.layer.cornerRadius = 15;
    button.layer.borderWidth = 1;
    button.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.08].CGColor;

    [button setTitle:@"  Messenger BG Plus" forState:UIControlStateNormal];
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

    table.tableHeaderView = header;
}

#pragma mark - Recursive View Scanner

static void BGScanViews(UIView *root, BOOL isChat, BOOL isInbox) {
    if (!root) return;

    BGHelper *helper = [BGHelper sharedInstance];

    NSString *name = BGClassName(root);

    // Transparent sticker and input tray
    if (helper.transparentStickerAndInputEnabled &&
        BGIsInputTray(root)) {

        root.backgroundColor = UIColor.clearColor;
        root.opaque = NO;
    }

    // Liquid Glass navigation bar
    if (helper.liquidGlassNavEnabled && BGIsNavigationBar(root)) {
        [helper applyLiquidGlassToBarView:root isStory:NO];
    }

    // Liquid Glass bottom tab bar
    if (helper.liquidGlassNavEnabled && BGIsTabBar(root)) {
        [helper applyLiquidGlassToBottomTabBar:root];
    }

    // Scan child views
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

    // Chat background and bubbles
    if (isChat) {
        [helper applyBackgroundToChatView:root];

        if (helper.styledChatBubblesEnabled) {
            [helper styleChatBubblesInView:root];
        }
    }

    // Inbox background
    if (isInbox && helper.showOnInboxEnabled) {
        [helper applyBackgroundToInboxView:root];
    }

    // Scan interface components
    BGScanViews(root, isChat, isInbox);

    // Settings entry
    BGAddSettingsButton(vc);

    // Navigation glass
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
