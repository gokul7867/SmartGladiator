//
//  Quote.m
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import "Quote.h"

@implementation Quote

- (instancetype)initWithDictionary:(NSDictionary *)dict {
    self = [super init];
    
    if (self) {
        _quoteText = dict[@"q"] ?: @"No Quote";
        _author = dict[@"a"] ?: @"Unknown";
        _isFavorite = NO; 
    }
    return self;
}

@end
