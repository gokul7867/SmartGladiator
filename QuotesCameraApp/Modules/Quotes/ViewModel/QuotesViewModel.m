//
//  QuotesViewModel.m
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import "QuotesViewModel.h"
#import "Quote.h"

@interface QuotesViewModel ()

@property (nonatomic, strong, readwrite) NSArray<Quote *> *quotes;
@property (nonatomic, strong) NSMutableArray<Quote *> *internalQuotes;

@end

@implementation QuotesViewModel

- (NSArray<Quote *> *)quotes {
    return [self.internalQuotes copy];
}

- (NSInteger)numberOfItems {
    return self.internalQuotes.count;
}

- (Quote *)quoteAtIndex:(NSInteger)index {
    if (index < self.internalQuotes.count) {
        return self.internalQuotes[index];
    }
    return nil;
}

#pragma mark - Favorite Toggle

- (void)toggleFavoriteAtIndex:(NSInteger)index {
    if (index < self.internalQuotes.count) {
        Quote *quote = self.internalQuotes[index];
        quote.isFavorite = !quote.isFavorite;
    }
}


- (void)fetchQuotes {
    self.state = QuotesStateLoading;
    if (self.onStateChange) self.onStateChange(self.state);
    
    NSURL *url = [NSURL URLWithString:@"https://zenquotes.io/api/quotes"];
    
    NSURLSessionDataTask *task = [[NSURLSession sharedSession]
        dataTaskWithURL:url
        completionHandler:^(NSData * _Nullable data,
                            NSURLResponse * _Nullable response,
                            NSError * _Nullable error) {
        
        dispatch_async(dispatch_get_main_queue(), ^{
            
            if (error) {
                self.state = QuotesStateError;
                if (self.onStateChange) self.onStateChange(self.state);
                return;
            }
            
            NSError *jsonError;
            NSArray *jsonArray = [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonError];
            
            if (jsonError || ![jsonArray isKindOfClass:[NSArray class]]) {
                self.state = QuotesStateError;
                if (self.onStateChange) self.onStateChange(self.state);
                return;
            }
            
            NSMutableArray *tempQuotes = [NSMutableArray array];
            
            for (NSInteger i = 0; i < jsonArray.count; i++) {
                NSDictionary *dict = jsonArray[i];
                Quote *quote = [[Quote alloc] initWithDictionary:dict];
                quote.themeColor = [self colorForIndex:i];
                [tempQuotes addObject:quote];
            }
            
            self.internalQuotes = tempQuotes;
            
            if (tempQuotes.count == 0) {
                self.state = QuotesStateEmpty;
            } else {
                self.state = QuotesStateLoaded;
            }
            
            if (self.onStateChange) self.onStateChange(self.state);
        });
    }];
    
    [task resume];
}

- (UIColor *)colorForIndex:(NSInteger)index {
    
    NSArray *colors = @[
        UIColor.systemBlueColor,
        UIColor.systemGreenColor,
        UIColor.systemPinkColor,
        UIColor.systemOrangeColor
    ];
    
    return colors[index % colors.count];
}

@end
