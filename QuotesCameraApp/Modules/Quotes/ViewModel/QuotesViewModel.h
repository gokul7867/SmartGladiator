//
//  QuotesViewModel.h
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import <Foundation/Foundation.h>

@class Quote;

NS_ASSUME_NONNULL_BEGIN

@interface QuotesViewModel : NSObject

typedef NS_ENUM(NSInteger, QuotesState) {
    QuotesStateIdle,
    QuotesStateLoading,
    QuotesStateLoaded,
    QuotesStateEmpty,
    QuotesStateError
};

@property (nonatomic, assign) QuotesState state;
@property (nonatomic, copy) void (^onStateChange)(QuotesState state);
@property (nonatomic, strong, readonly) NSArray<Quote *> *quotes;

- (void)fetchQuotes;
- (NSInteger)numberOfItems;
- (Quote *)quoteAtIndex:(NSInteger)index;
- (void)toggleFavoriteAtIndex:(NSInteger)index;
@end

NS_ASSUME_NONNULL_END
