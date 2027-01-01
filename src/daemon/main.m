#import "AWGateway.h"
#include <signal.h>
int main(void) {
    @autoreleasepool {
        signal(SIGPIPE, SIG_IGN);
        AWServe();
    }
    return 1;
}
