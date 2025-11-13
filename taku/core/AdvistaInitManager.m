//
//  AdvistaInitManager.m
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/16.
//

#import "AdvistaInitManager.h"
#import "advista/advista.h"

@interface AdvistaInitManager () <AdvistaInitListener>
@end

@implementation AdvistaInitManager

+ (instancetype)sharedManager {
    static AdvistaInitManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[AdvistaInitManager alloc] init];
    });
    return sharedManager;
}

+ (void)initWithCustomInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo {
    if ([AdvistaInitManager sharedManager].isInitSucceed) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *appId = serverInfo[@"app_id"];
        [self initAdvistaSdk:appId];
    });
}

+ (void)initAdvistaSdk:(NSString *)appId {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSString *bundleId = [[NSBundle mainBundle] bundleIdentifier];
        AdvistaSDKConfig *config = [[AdvistaSDKConfig alloc]init];
        config.appId = appId;
        config.bundleId = bundleId;
        config.debugMode = YES;
        [[AdvistaSDK sharedInstance]setupWithConf:config listener:[AdvistaInitManager sharedManager]];
    });
}

- (NSString *)versionsString {
    return AdvistaSDK.getVersion;
}

- (void)onInitFailed:(NSInteger)code errorMsg:(nonnull NSString *)errorMsg {
    self.isInitSucceed = NO;
}

- (void)onInitSuccess {
    self.isInitSucceed = YES;
}

@end
