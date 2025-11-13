//
//  AdvistaNativeRenderer.m
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/13.
//

#import "AdvistaNativeRenderer.h"
#import "AdvistaAdapterNativeCustomEvent.h"
#import "advista/advista.h"


@interface AdvistaNativeRenderer ()

@property (nonatomic, readonly, weak) AdvistaAdapterNativeCustomEvent *customEvent;

@end

@implementation AdvistaNativeRenderer

- (void)renderOffer:(ATNativeADCache *)offer {
    [super renderOffer:offer];
    
    _customEvent = offer.assets[kATAdAssetsCustomEventKey];
    _customEvent.adView = self.ADView;
    self.ADView.customEvent = _customEvent;
    
    id value = offer.assets[kATAdAssetsCustomObjectKey];
    
    // 模板渲染
    if ([value isKindOfClass:[AdvistaTemplateAd class]]) {
        AdvistaTemplateAd *feedAd = (AdvistaTemplateAd *)value;
        feedAd.getAdView.frame = self.ADView.bounds;
        [self.ADView addSubview:feedAd.getAdView];
        feedAd.getAdView.center = CGPointMake(CGRectGetMidX(self.ADView.bounds), CGRectGetMidY(self.ADView.bounds));
    }
    
    // 自渲染
    if ([value isKindOfClass:[AdvistaNativeFeedsData class]]) {
        AdvistaNativeFeedsData *nativeAd = (AdvistaNativeFeedsData *)value;
        [nativeAd registerSelfRenderViews:self.ADView clickViews:[self.ADView clickableViews] shakeWidth:0 shakeHeight:0];
    }
}

- (UIView *)getNetWorkMediaView {
    // 先调用了这里
    ATNativeADCache *offer = (ATNativeADCache *)self.ADView.nativeAd;
    id valueOri = offer.assets[kATAdAssetsCustomObjectKey];
    
    AdvistaNativeFeedsData *data = valueOri;
    if ([valueOri isKindOfClass:[AdvistaNativeFeedsData class]] && (data.getMaterialType == 1)) {
        return (UIView*)data.getVideoPlayer;
    }
    
    return nil;
}

- (BOOL)isVideoContents {
    ATNativeADCache *offer = (ATNativeADCache *)self.ADView.nativeAd;
    id valueOri = offer.assets[kATAdAssetsCustomObjectKey];
    AdvistaNativeFeedsData *data = valueOri;
    if (data) {
        return [data.adDataProxy.adType  isEqual: @"1"];
    }
    return NO;
}

- (void)dealloc {
    ATNativeADCache *offer = (ATNativeADCache *)self.ADView.nativeAd;
    id valueOri = offer.assets[kATAdAssetsCustomObjectKey];
    AdvistaNativeFeedsData *data = valueOri;
    if (data) {
        [data destroy];
    }
}

@end
