//
//  AdvistaNativeAdapter.m
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/13.
//

#import "AdvistaNativeAdapter.h"
#import "advista/advista.h"
#import "AdvistaAdapterNativeCustomEvent.h"
#import "AdvistaNativeRenderer.h"
#import "AdvistaNativeLoader.h"
#import "AdvistaInitManager.h"

@interface AdvistaNativeAdapter()

@property (nonatomic, strong) AdvistaAdapterNativeCustomEvent *event;
@property (nonatomic, strong) AdvistaNativeLoader *loader;
@end

@implementation AdvistaNativeAdapter

static AdvistaNativeLoader *nativeLoader = nil;

+ (void)bidRequestWithPlacementModel:(ATPlacementModel *)placementModel unitGroupModel:(ATUnitGroupModel *)unitGroupModel info:(NSDictionary *)info completion:(void(^)(ATBidInfo *bidInfo, NSError *error))completion {
    
    NSString *unitId = info[@"slot_id"];
    if (!unitId || unitId.length == 0) {
        if (completion) {
            completion(nil, [NSError errorWithDomain:@"com.jiaads.advista" code:0 userInfo:@{NSLocalizedDescriptionKey: @"Advista SDK unit ID is missing."}]);
        }
    }
    nativeLoader = [[AdvistaNativeLoader alloc] init];
    nativeLoader.unitGroup = unitGroupModel;
    nativeLoader.placementID = placementModel.placementID;
    nativeLoader.unitID = unitId;
    nativeLoader.bidCompletion = completion;
    [nativeLoader beginBidAdWithInfo:info];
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
    }
    self.loader = [[AdvistaNativeLoader alloc] init];
    self.loader.unitID = unitId;
    AdvistaAdapterNativeCustomEvent *customEvent = [[AdvistaAdapterNativeCustomEvent alloc] initWithInfo:serverInfo localInfo:localInfo];
    customEvent.requestCompletionBlock = completion;
    customEvent.loader = self.loader;
    self.loader.customEvent = customEvent;
    [self.loader beignLoadAdWithInfo:serverInfo localInfo:localInfo];
    _event = customEvent;
}

+ (Class)rendererClass {
    return [AdvistaNativeRenderer class];
}

@end
