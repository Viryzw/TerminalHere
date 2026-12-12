#import "FolderLink.h"
int main(void) {
    @autoreleasepool {
        for (NSString *path in @[@"/", [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/Projects/TerminalHere"], @"/tmp/访达测试 Test's folder", @"/tmp/a?b#c%20&d+e", @"/tmp/😊 $HOME; \n"]) {
            NSURL *folder = [NSURL fileURLWithPath:path isDirectory:YES];
            NSCAssert([THFolder(THLink(folder)).path isEqualToString:path], @"Path changed: %@", path);
        }
        for (NSString *bad in @[@"file:///tmp/", @"https://folder/path", @"terminalhere-local://" TH_HOST @"/path%00", @"terminalhere-local://wrong/tmp", @"terminalhere-local://" TH_HOST @"/tmp?q=1"]) {
            NSCAssert(!THFolder([NSURL URLWithString:bad]), @"Invalid input accepted: %@", bad);
        }
        puts("10 checks passed");
    }
    return 0;
}
