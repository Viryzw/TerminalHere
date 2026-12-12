#import "FolderLink.h"
#import <os/log.h>
#import <AppKit/AppKit.h>
#import <FinderSync/FinderSync.h>

@interface TerminalHereMenu : FIFinderSync
@end

@implementation TerminalHereMenu
- (instancetype)init {
    if ((self = [super init])) {
        // Register for Finder background menus. No badge, sync or file callbacks.
        [FIFinderSyncController defaultController].directoryURLs =
            [NSSet setWithObject:[NSURL fileURLWithPath:@"/" isDirectory:YES]];
    }
    return self;
}

- (NSMenu *)menuForMenuKind:(FIMenuKind)kind {
    if (kind != FIMenuKindContextualMenuForContainer) return nil;
    NSURL *folder = [FIFinderSyncController defaultController].targetedURL;
    if (!folder.isFileURL) return nil;
    NSMenu *menu = [NSMenu new];
    NSMenuItem *item = [menu addItemWithTitle:@"TerminalHere"
                                       action:@selector(openHere:)
                                keyEquivalent:@""];
    item.image = [NSImage imageWithSystemSymbolName:@"terminal" accessibilityDescription:@"终端"];
    return menu;
}

static void showError(NSString *message) {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSAlert *alert = [NSAlert new];
        alert.messageText = @"无法在终端中打开此文件夹";
        alert.informativeText = message;
        [alert addButtonWithTitle:@"好"];
        [alert runModal];
    });
}

- (void)openHere:(id)sender {
    // Query inside the action so the target belongs to this Finder window.
    NSURL *folder = [FIFinderSyncController defaultController].targetedURL;
    NSURL *link = THLink(folder);
    if (!link) {
        showError(@"请在普通文件夹的空白处点按右键。");
        return;
    }
    // .app/Contents/PlugIns/TerminalHereMenu.appex
    NSURL *host = NSBundle.mainBundle.bundleURL.URLByDeletingLastPathComponent
        .URLByDeletingLastPathComponent.URLByDeletingLastPathComponent;
    NSWorkspaceOpenConfiguration *config = [NSWorkspaceOpenConfiguration configuration];
    config.activates = NO;
    config.promptsUserIfNeeded = NO;
    [[NSWorkspace sharedWorkspace] openURLs:@[link] withApplicationAtURL:host
                             configuration:config
                         completionHandler:^(NSRunningApplication *app, NSError *error) {
        if (error) {
            os_log_error(OS_LOG_DEFAULT, "TerminalHere handoff failed: %{public}@ %ld",error.domain,(long)error.code);
            showError([NSString stringWithFormat:@"%@（%@ %ld）",error.localizedDescription,error.domain,(long)error.code]);
        }
    }];
}
@end
