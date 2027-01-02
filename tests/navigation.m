#import "AWSafariNavigation.m"
#include <assert.h>
static BOOL enabled;
BOOL AWEnabled(void) { return enabled; }
int main(void) {
    @autoreleasepool {
        NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"https://example.com/page?q=1#ref"]];
        assert(ReaderRequest(req)==req);
        enabled=YES;
        assert([[[ReaderRequest(req) URL] absoluteString] isEqual:AW_ORIGIN @"/https/example.com/page?q=1#ref"]);
        assert([AWRoute([NSURL URLWithString:@"https://docs.python.org/3/"]) isEqual:AW_ORIGIN @"/https/docs.python.org/3/"]);
        req.HTTPMethod=@"POST";
        assert(ReaderRequest(req)==req);
        req.HTTPMethod=@"GET";
        [req setValue:@"private" forHTTPHeaderField:@"Cookie"];
        assert(ReaderRequest(req)==req);
        for (NSString *s in @[@"http://127.0.0.1:8080/",@"https://192.168.0.1/",@"https://localhost/",@"https://printer.local/",@"https://user@example.com/",@"https://[::1]/"]) {
            assert(!AWRoute([NSURL URLWithString:s]));
        }
        assert([AWRoute([NSURL URLWithString:@"http://example.com/"]) isEqual:AW_ORIGIN @"/https/example.com/"]);
    }
    return 0;
}
