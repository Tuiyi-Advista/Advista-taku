//
//  AdvistaInitManager.h
//  jiaadsapp
//
//  Created by 苹果 on 2025/10/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvistaInitManager : NSObject

@property (atomic, assign) BOOL isInitSucceed;

+ (instancetype)sharedManager;

+ (void)initWithCustomInfo:(NSDictionary *)serverInfo localInfo:(NSDictionary *)localInfo;

@end

NS_ASSUME_NONNULL_END
