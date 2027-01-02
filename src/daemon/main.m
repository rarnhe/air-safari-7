#import "AWGateway.h"
#include <notify.h>

// Keep the switch independent of the keyboard. Only airvoice7d owns port 8080.
int main(void) {
    @autoreleasepool {
        int state, toggle;
        if (notify_register_check(AW_STATE,&state) != NOTIFY_STATUS_OK) return 1;
        notify_set_state(state,0);
        notify_post(AW_STATE);
        if (notify_register_dispatch(AW_TOGGLE,&toggle,dispatch_get_main_queue(),^(int token){
            uint64_t previous = 0;
            notify_get_state(state,&previous);
            notify_set_state(state,!previous);
            notify_post(AW_STATE);
        }) != NOTIFY_STATUS_OK) return 1;
        dispatch_main();
    }
}
