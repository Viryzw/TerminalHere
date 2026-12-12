// Build-time drawing for the application icon. Coordinates are in a 1024 square.
#import <AppKit/AppKit.h>
static NSColor *rgb(int hex) {
    return [NSColor colorWithSRGBRed:((hex>>16)&255)/255.0 green:((hex>>8)&255)/255.0 blue:(hex&255)/255.0 alpha:1];
}
static void tile(NSRect rect, int radius, int top, int bottom) {
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius];
    [[[NSGradient alloc] initWithStartingColor:rgb(bottom) endingColor:rgb(top)] drawInBezierPath:path angle:90];
}
int main(int argc, const char **argv) {
    @autoreleasepool {
        if (argc != 2) return 1;
        for (int size = 16; size <= 512; size *= 2) {
            if (size == 64) continue;
            for (int scale = 1; scale <= 2; scale++) {
                int n = size * scale;
                NSBitmapImageRep *bitmap = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:n pixelsHigh:n bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
                [NSGraphicsContext saveGraphicsState];
                [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:bitmap]];
                NSAffineTransform *t = [NSAffineTransform transform];
                [t scaleBy:n/1024.0]; [t concat];
                tile(NSMakeRect(100,100,824,824),188,0x274361,0x0A172C);
                tile(NSMakeRect(193,423,290,327),60,0x9DEBFF,0x309BFA);
                tile(NSMakeRect(193,271,638,419),60,0x70D9FF,0x1378F1);
                tile(NSMakeRect(193,271,638,361),60,0x3071BC,0x10428D);
                NSBezierPath *p = [NSBezierPath bezierPath];
                [p moveToPoint:NSMakePoint(346,538)]; [p lineToPoint:NSMakePoint(461,450)]; [p lineToPoint:NSMakePoint(346,362)];
                [p moveToPoint:NSMakePoint(531,362)]; [p lineToPoint:NSMakePoint(679,362)];
                [p setLineWidth:48]; p.lineCapStyle = NSLineCapStyleRound; p.lineJoinStyle = NSLineJoinStyleRound;
                [[NSColor whiteColor] setStroke]; [p stroke];
                [NSGraphicsContext restoreGraphicsState];
                NSString *file = [NSString stringWithFormat:@"%s/icon_%dx%d%@.png",argv[1],size,size,scale==2?@"@2x":@""];
                if (![[bitmap representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:file atomically:YES]) return 2;
            }
        }
    }
    return 0;
}
