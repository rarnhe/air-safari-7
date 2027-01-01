#import "AWGateway.h"
#include <notify.h>

// The application sends a toggle request. Only the daemon publishes readiness.
BOOL AWEnabled(void) {
    static int token = -1;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ notify_register_check(AW_STATE, &token); });
    uint64_t value = 0;
    return token >= 0 && notify_get_state(token, &value) == NOTIFY_STATUS_OK && value == 1;
}
