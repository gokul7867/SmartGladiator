//
//  Quote.h
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Quote : NSObject

@property (nonatomic, strong) NSString *quoteText;
@property (nonatomic, strong) NSString *author;
@property (nonatomic, assign) BOOL isFavorite;
@property (nonatomic, strong) UIColor *themeColor;
@property (nonatomic, strong) NSString *quoteId;

- (instancetype)initWithDictionary:(NSDictionary *)dict;

@end

NS_ASSUME_NONNULL_END
