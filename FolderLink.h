#import <Foundation/Foundation.h>

// A private message, explicitly addressed to this bundle via NSWorkspace.
// Ignore unsolicited links (e.g. from websites) without the per-build tag.
// This is not a secret against local applications that can read the binary.
#define TH_HOST @"folder-" TH_BUILD_TAG
static inline NSURL *THLink(NSURL *folder) {
    if (!folder.isFileURL || !folder.path.isAbsolutePath) return nil;
    NSURLComponents *parts = [NSURLComponents new];
    parts.scheme = @"terminalhere-local";
    parts.host = TH_HOST;
    parts.path = folder.path;
    return parts.URL;
}

static inline NSURL *THFolder(NSURL *link) {
    if (![link.scheme isEqualToString:@"terminalhere-local"] ||
        ![link.host isEqualToString:TH_HOST] || link.query || link.fragment ||
        link.port || link.user || link.password) return nil;
    NSString *path = [NSURLComponents componentsWithURL:link resolvingAgainstBaseURL:NO].path;
    if (!path.isAbsolutePath || [path containsString:@"\0"] || ![path hasPrefix:@"/"]) return nil;
    return [NSURL fileURLWithPath:path isDirectory:YES];
}
