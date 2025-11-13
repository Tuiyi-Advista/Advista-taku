//
//  AdvistaSplashAdapter.m
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/11.
//

#import "AdvistaSplashAdapter.h"
#import "advista/advista.h"
#import <AnyThinkSplash/AnyThinkSplash.h>
#import "AdvistaAdapterSplashCustomEvent.h"
#import "AdvistaInitManager.h"
#import "AdvistaSplashLoader.h"

@interface AdvistaSplashAdapter()

@property (nonatomic, strong) AdvistaAdapterSplashCustomEvent *event;
@property (nonatomic, strong) AdvistaSplashLoader *loader;
@end

@implementation AdvistaSplashAdapter

static AdvistaSplashLoader *splashLoader = nil;

+ (void)bidRequestWithPlacementModel:(ATPlacementModel *)placementModel unitGroupModel:(ATUnitGroupModel *)unitGroupModel info:(NSDictionary *)info completion:(void(^)(ATBidInfo *bidInfo, NSError *error))completion {
    NSLog(@"AdvistaSplashLoader bidRequestWithPlacementModel");
    NSString *unitId = info[@"slot_id"];
    if (!unitId || unitId.length == 0) {
        if (completion) {
            completion(nil, [NSError errorWithDomain:@"com.jiaads.advista" code:0 userInfo:@{NSLocalizedDescriptionKey : @"Advista SDK unit ID is missing."}]);
        }
    }
    
    NSTimeInterval tolerateTimeout = info[kATSplashExtraTolerateTimeoutKey] ? [info[kATSplashExtraTolerateTimeoutKey] doubleValue] : 5.0;
    [AdvistaInitManager initWithCustomInfo:info localInfo:info];
    
    splashLoader = [[AdvistaSplashLoader alloc] init];
    splashLoader.unitGroup = unitGroupModel;
    splashLoader.placementID = placementModel.placementID;
    splashLoader.unitID = unitId;
    splashLoader.tolerateTimeout = tolerateTimeout;
    splashLoader.bidCompletion = completion;
    [splashLoader beginBidAdWithInfo:info];

}


- (instancetype)initWithNetworkCustomInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo {
    NSLog(@"AdvistaSplashLoader initWithNetworkCustomInfo");
    self = [super init];
    if (self) {
        [AdvistaInitManager initWithCustomInfo:serverInfo localInfo:localInfo];
    }
    return self;
}

- (void)loadADWithInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo completion:(void (^)(NSArray *, NSError *))completion {
    NSLog(@"AdvistaSplashLoader loadADWithInfo");
    NSTimeInterval tolerateTimeout = localInfo[kATSplashExtraTolerateTimeoutKey] ? [localInfo[kATSplashExtraTolerateTimeoutKey] doubleValue] : 5.0;
    
    NSString *unitId = serverInfo[@"slot_id"];
    if (!unitId || unitId.length == 0) {
        if (completion) {
            completion(nil, [NSError errorWithDomain:@"com.jiaads.advista" code:0 userInfo:@{NSLocalizedDescriptionKey: @"Advista SDK unit ID is missing."}]);
        }
    }
    _loader = [[AdvistaSplashLoader alloc] init];
    _loader.unitID = unitId;
    AdvistaAdapterSplashCustomEvent *customEvent = [[AdvistaAdapterSplashCustomEvent alloc] initWithInfo:serverInfo localInfo:localInfo];
    customEvent.requestCompletionBlock = completion;
    customEvent.loader = _loader;
    _loader.customEvent = customEvent;
    [_loader beignLoadAdWithInfo:serverInfo localInfo:localInfo];
    _event = customEvent;
}

+ (BOOL)adReadyWithCustomObject:(id)customObject info:(NSDictionary *)info {
    if ([customObject isKindOfClass:[AdvistaTemplateAd class]]) {
        AdvistaTemplateAd *templateAd = (AdvistaTemplateAd*)customObject;
        return templateAd.isReady;
    }
    return NO;
}

+ (void)showSplash:(ATSplash *)splash localInfo:(NSDictionary *)localInfo delegate:(id)delegate {
    UIWindow *window = localInfo[kATSplashExtraWindowKey];
    
//    NSDictionary *extra = splash.customEvent.localInfo;
    
//    UIView *bottomView = extra[kATSplashExtraContainerViewKey];
    
    AdvistaTemplateAd *templateAd = splash.customObject;
    AdvistaAdapterSplashCustomEvent *customEvent = (AdvistaAdapterSplashCustomEvent *)splash.customEvent;
    customEvent.delegate = delegate;
    [templateAd showAdInWindow:window];
}

@end
