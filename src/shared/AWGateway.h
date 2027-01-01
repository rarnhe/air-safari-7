#pragma once
#import <Foundation/Foundation.h>
#define AW_ORIGIN @"http://127.0.0.1:8080"
#define AW_STATE "com.local.airweb7.enabled"
#define AW_TOGGLE "com.local.airweb7.toggle"
NSString *AWRoute(NSURL *url);
NSURL *AWTarget(NSString *path);
NSString *AWReader(NSData *data, NSURL *base);
NSData *AWLoad(NSURL *url, NSString **mime);
NSData *AWChat(NSData *input);
void AWServe(void);
BOOL AWEnabled(void);
void AWInstallNavigation(void);
