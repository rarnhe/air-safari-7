#import "AWGateway.h"
#import <objc/runtime.h>
#if TARGET_OS_IPHONE
#import <substrate.h>
#endif



static id ReaderRequest(id arg) {
    if (![arg isKindOfClass:[NSURLRequest class]] || !AWEnabled()) return arg;
    NSURLRequest *r = arg;
    if (![r.HTTPMethod isEqual:@"GET"] || r.HTTPBody || r.HTTPBodyStream ||
        (r.mainDocumentURL && ![r.mainDocumentURL isEqual:r.URL]) ||
        [r valueForHTTPHeaderField:@"Authorization"] || [r valueForHTTPHeaderField:@"Cookie"]) return arg;
    NSString *local = AWRoute(r.URL);
    // Never clone headers, credentials or cookies into a localhost request.
    return local ? [NSURLRequest requestWithURL:[NSURL URLWithString:local]] : arg;
}

#if TARGET_OS_IPHONE
typedef void (*Load)(id, SEL, id);
static Load tabLoad, webLoad;
static void Tab(id obj, SEL sel, id req) { tabLoad(obj, sel, ReaderRequest(req)); }
static void Web(id obj, SEL sel, id req) { webLoad(obj, sel, ReaderRequest(req)); }

static BOOL Install(NSString *name, Load hook, Load *original) {
    Class cls = NSClassFromString(name);
    SEL sel = NSSelectorFromString(@"loadRequest:");
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 3) return NO;
    char type[32];
    method_getReturnType(m, type, sizeof(type));
    if (*type != 'v') return NO;
    method_getArgumentType(m, 2, type, sizeof(type));
    if (*type != '@') return NO;
    MSHookMessageEx(cls, sel, (IMP)hook, (IMP *)original);
    return *original != NULL;
}

void AWInstallNavigation(void) {
    BOOL tab = Install(@"TabDocument", Tab, &tabLoad);
    BOOL web = Install(@"UIWebView", Web, &webLoad);
    NSLog(@"[AirWeb7] loadRequest hooks tab=%d web=%d", tab, web);
}
#endif
