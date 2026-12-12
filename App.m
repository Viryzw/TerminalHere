#import <AppKit/AppKit.h>
#import <FinderSync/FinderSync.h>
#import <sys/stat.h>
#import "FolderLink.h"

@interface TerminalHereApp : NSObject <NSApplicationDelegate>
@property BOOL didReceiveFolder;
@property BOOL showingSettings;
@property NSInteger pending;
@end

@implementation TerminalHereApp
- (void)finishIfIdle {
    if (!self.pending && !self.showingSettings) [NSApp terminate:nil];
}

- (void)showError:(NSString *)message {
    NSAlert *alert = [NSAlert new];
    alert.messageText = @"无法在终端中打开此文件夹";
    alert.informativeText = message;
    [alert addButtonWithTitle:@"好"];
    [NSApp activate];
    [alert runModal];
}

- (void)application:(NSApplication *)app openURLs:(NSArray<NSURL *> *)urls {
    self.didReceiveFolder = YES;
    NSURL *folder = urls.count == 1 ? THFolder(urls.firstObject) : nil;
    struct stat info;
    // Only an existing directory may be handed to Terminal. Never pass a script.
    if (!folder) { [self finishIfIdle]; return; }
    if (stat(folder.fileSystemRepresentation, &info) || !S_ISDIR(info.st_mode)) {
        [self showError:@"请确认文件夹仍然存在且可以访问。"];
        [self finishIfIdle];
        return;
    }
    self.pending++;
    NSURL *terminal = [NSURL fileURLWithPath:@"/System/Applications/Utilities/Terminal.app" isDirectory:YES];
    NSWorkspaceOpenConfiguration *config = [NSWorkspaceOpenConfiguration configuration];
    config.activates = YES;
    config.promptsUserIfNeeded = NO;
    [[NSWorkspace sharedWorkspace] openURLs:@[folder] withApplicationAtURL:terminal
                             configuration:config
                         completionHandler:^(NSRunningApplication *opened, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) [self showError:error.localizedDescription];
            self.pending--;
            [self finishIfIdle];
        });
    }];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    if (self.didReceiveFolder) return;
    self.showingSettings = YES;
    [NSApp activate];
    BOOL enabled = [FIFinderSyncController isExtensionEnabled];
    NSAlert *panel = [NSAlert new];
    panel.messageText = enabled ? @"访达菜单已启用" : @"启用「在终端中打开」";
    panel.informativeText = enabled
        ? @"在访达文件夹的空白处点按右键，或用双指轻点触控板，然后选择「在终端中打开」。\n\n关闭此窗口后仍可使用。请保留本应用。"
        : @"请在「系统设置」的「通用」→「登录项与扩展」中，找到「在终端中打开」，启用访达扩展。\n\n随后在访达文件夹的空白处点按右键，选择「在终端中打开」。";
    [panel addButtonWithTitle:enabled ? @"完成" : @"打开系统设置"];
    [panel addButtonWithTitle:enabled ? @"管理扩展…" : @"稍后"];
    NSModalResponse reply = [panel runModal];
    if (reply == (enabled ? NSAlertSecondButtonReturn : NSAlertFirstButtonReturn)) {
        [FIFinderSyncController showExtensionManagementInterface];
    }
    self.showingSettings = NO;
    [self finishIfIdle];
}
@end

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        __attribute__((objc_precise_lifetime)) TerminalHereApp *delegate = [TerminalHereApp new];
        NSApp.delegate = delegate;
        [NSApp run];
    }
    return 0;
}
