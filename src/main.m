#import <UIKit/UIKit.h>
#import "AWGateway.h"
#include <notify.h>

@interface AWApp : UIResponder <UIApplicationDelegate>
@property(nonatomic, strong) UIWindow *window;
@property(nonatomic, strong) UIButton *toggle;
@property(nonatomic, strong) UIButton *open;
@end

@implementation AWApp
- (void)refresh {
    BOOL enabled = AWEnabled();
    [self.toggle setTitle:enabled ? @"关闭 Safari 阅读模式" : @"开启 Safari 阅读模式" forState:UIControlStateNormal];
    self.open.enabled = enabled;
    [UIApplication sharedApplication].applicationIconBadgeNumber = enabled ? 1 : 0;
}
- (void)toggleMode {
    notify_post(AW_TOGGLE);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500*NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ [self refresh]; });
}
- (void)openHome {
    if (AWEnabled()) [[UIApplication sharedApplication] openURL:[NSURL URLWithString:AW_ORIGIN @"/"]];
}
- (void)applicationDidBecomeActive:(UIApplication *)app { [self refresh]; }
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    UIViewController *vc = [UIViewController new];
    vc.title = @"AirWeb7";
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:vc];
    vc.view.backgroundColor = [UIColor whiteColor];
    self.toggle = [UIButton buttonWithType:UIButtonTypeSystem];
    self.open = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.open setTitle:@"在 Safari 中打开首页" forState:UIControlStateNormal];
    [self.toggle addTarget:self action:@selector(toggleMode) forControlEvents:UIControlEventTouchUpInside];
    [self.open addTarget:self action:@selector(openHome) forControlEvents:UIControlEventTouchUpInside];
    CGFloat y = 104;
    for (UIButton *b in @[self.toggle,self.open]) {
        b.frame = CGRectMake(0,y,vc.view.bounds.size.width,54);
        b.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [vc.view addSubview:b];
        y += 58;
    }
    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20,y,vc.view.bounds.size.width-40,110)];
    hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    hint.textAlignment = NSTextAlignmentCenter;
    hint.numberOfLines = 0;
    hint.text = @"自动转换公开网页，局域网直连。\n不支持网页登录。\n请安装新版 Air Voice 和 Air Web，再重启 Safari。";
    [vc.view addSubview:hint];
    [self.window makeKeyAndVisible];
    int token;
    notify_register_dispatch(AW_STATE, &token, dispatch_get_main_queue(), ^(int t){ [self refresh]; });
    [self refresh];
    return YES;
}
@end

int main(int argc, char **argv) {
    @autoreleasepool { return UIApplicationMain(argc,argv,nil,NSStringFromClass([AWApp class])); }
}
