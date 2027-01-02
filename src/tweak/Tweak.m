#import "AWGateway.h"

__attribute__((constructor)) static void AirWebInit(void) {
    @autoreleasepool {
        if ([[NSBundle mainBundle].bundleIdentifier isEqual:@"com.apple.mobilesafari"])
            dispatch_async(dispatch_get_main_queue(), ^{ AWInstallNavigation(); });
    }
}
