#import <Cocoa/Cocoa.h>

#include "hello/hello.hpp"

#include <string>

@interface AppDelegate : NSObject <NSApplicationDelegate>
@property (strong, nonatomic) NSWindow *window;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    (void)notification;

    const NSRect frame = NSMakeRect(0.0, 0.0, 560.0, 240.0);
    NSWindow *window = [[NSWindow alloc]
        initWithContentRect:frame
                  styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                             NSWindowStyleMaskMiniaturizable)
                    backing:NSBackingStoreBuffered
                      defer:NO];
    self.window = window;
    window.title = @"Hello World — C++ macOS";
    [window center];

    const std::string text(hello::message());
    NSTextField *label = [NSTextField labelWithString:[NSString stringWithUTF8String:text.c_str()]];
    label.font = [NSFont systemFontOfSize:30.0 weight:NSFontWeightSemibold];
    label.alignment = NSTextAlignmentCenter;
    label.frame = NSMakeRect(20.0, 95.0, 520.0, 50.0);
    label.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [window.contentView addSubview:label];

    [window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    (void)sender;
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    (void)argc;
    (void)argv;
    @autoreleasepool {
        [NSApplication sharedApplication];
        AppDelegate *delegate = [[AppDelegate alloc] init];
        NSApp.delegate = delegate;
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp run];
    }
    return 0;
}
