//
//  AdvistaInterestialAdapter.m
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/13.
//

#import "AdvistaInterestialAdapter.h"
#import "advista/advista.h"
#import "AdvistaAdapterInterestialCustomEvent.h"
#import "AdvistaInitManager.h"
#import "AdvistaInterestialLoader.h"
//#import "AdvistaAdBidManager.h"

@interface AdvistaInterestialAdapter()

@property (nonatomic, strong) AdvistaAdapterInterestialCustomEvent *event;
@property (nonatomic, strong) AdvistaInterestialLoader *loader;

@end

@implementation AdvistaInterestialAdapter

static AdvistaInterestialLoader *interestialLoader = nil;

+ (void)bidRequestWithPlacementModel:(ATPlacementModel *)placementModel unitGroupModel:(ATUnitGroupModel *)unitGroupModel info:(NSDictionary *)info completion:(void(^)(ATBidInfo *bidInfo, NSError *error))completion {
    
    NSString *unitId = info[@"slot_id"];
    if (!unitId) {
        if (completion) {
            completion(nil,[NSError errorWithDomain:@"com.jiaads.advista" code:0 userInfo:@{NSLocalizedDescriptionKey : @"Advista SDK unit ID is missing."}]);
        }
        return;
    }
    
    [AdvistaInitManager initWithCustomInfo:info localInfo:info];
    
    interestialLoader = [[AdvistaInterestialLoader alloc] init];
    interestialLoader.unitGroup = unitGroupModel;
    interestialLoader.placementID = placementModel.placementID;
    interestialLoader.unitID = unitId;
    interestialLoader.bidCompletion = completion;
    [interestialLoader beginBidAdWithInfo:info];
//    [YTTKAdBidManager.shared saveAdLoader:loader];

}

- (instancetype)initWithNetworkCustomInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo {
    self = [super init];
    if (self) {
        [AdvistaInitManager initWithCustomInfo:serverInfo localInfo:localInfo];
    }
    return self;
}

- (void)loadADWithInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo completion:(void (^)(NSArray *, NSError *))completion {
    NSString *unitId = serverInfo[@"slot_id"];
    if (!unitId || unitId.length == 0) {
        if (completion) {
            completion(nil, [NSError errorWithDomain:@"com.jiaads.advista" code:0 userInfo:@{NSLocalizedDescriptionKey: @"Advista SDK unit ID is missing."}]);
        }
        return;
    }
    self.loader = [[AdvistaInterestialLoader alloc] init];
    self.loader.unitID = unitId;
    AdvistaAdapterInterestialCustomEvent * customEvent = [[AdvistaAdapterInterestialCustomEvent alloc] initWithInfo:serverInfo localInfo:localInfo];
    customEvent.requestCompletionBlock = completion;
    customEvent.loader = self.loader;
    self.loader.customEvent = customEvent;
    [self.loader beignLoadAdWithInfo:serverInfo localInfo:localInfo];
    _event = customEvent;
}

+ (BOOL)adReadyWithCustomObject:(id)customObject info:(NSDictionary *)info {
    if ([customObject isKindOfClass:[AdvistaTemplateAd class]]) {
        AdvistaTemplateAd *templateAd = (AdvistaTemplateAd*)customObject;
        return templateAd.isReady;
    }
    return NO;
}

+ (void)showInterstitial:(ATInterstitial *)interstitial inViewController:(UIViewController *)viewController delegate:(id)delegate {
    interstitial.customEvent.delegate = delegate;
    AdvistaTemplateAd *interstitialAd = interstitial.customObject;
    [interstitialAd showAdInWindow:viewController.view.window];
}


@end
