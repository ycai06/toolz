#import <AppKit/AppKit.h>
#define RGB(r,g,b) [NSColor colorWithSRGBRed:r/255. green:g/255. blue:b/255. alpha:1]
#define TILE(x,y,w,h,r) [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(x,y,w,h) xRadius:r yRadius:r]
static void draw(int n, NSString *file, BOOL fixture) {
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:n pixelsHigh:n bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    CGContextRef c = NSGraphicsContext.currentContext.CGContext;
    CGContextScaleCTM(c,n/1024.,n/1024.);
    if (fixture) {
        [NSColor.whiteColor setFill]; NSRectFill(NSMakeRect(0,0,1024,1024));
        [@"Toolz for macOS" drawAtPoint:NSMakePoint(60,460) withAttributes:@{NSFontAttributeName:[NSFont systemFontOfSize:106],NSForegroundColorAttributeName:NSColor.blackColor}];
    } else {
        NSBezierPath *tile=TILE(144,144,736,736,169);
        CGContextSaveGState(c);
        CGContextSetShadowWithColor(c,CGSizeMake(0,-14),22,[NSColor colorWithWhite:0 alpha:.24].CGColor);
        [RGB(15,26,42) setFill]; [tile fill];
        CGContextRestoreGState(c);
        [[[NSGradient alloc] initWithStartingColor:RGB(47,70,89) endingColor:RGB(10,17,32)] drawInBezierPath:tile angle:-70];
        [[NSColor colorWithWhite:1 alpha:.18] setStroke]; tile.lineWidth=5; [tile stroke];
        NSBezierPath *mark=TILE(262,613,342,124,42);
        [mark appendBezierPath:TILE(450,287,124,390,42)];
        [[[NSGradient alloc] initWithStartingColor:RGB(98,235,183) endingColor:RGB(228,255,250)] drawInBezierPath:mark angle:90];
        [RGB(81,242,170) setFill]; [TILE(638,613,124,124,42) fill];
    }
    [NSGraphicsContext restoreGraphicsState];
    if (![[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:file atomically:YES]) abort();
}
int main(void) { @autoreleasepool {
    for (int n=16;n<=512;n*=2) {
        if (n==64) continue;
        NSString *base=[NSString stringWithFormat:@"target/Toolz.iconset/icon_%dx%d",n,n];
        draw(n,[base stringByAppendingString:@".png"],NO);
        draw(n*2,[base stringByAppendingString:@"@2x.png"],NO);
    }
    draw(128,@"tray.png",NO);
    draw(512,@"packaging/macos/ocr-test.png",YES);
} }
