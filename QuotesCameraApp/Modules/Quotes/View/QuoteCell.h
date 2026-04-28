//
//  QuoteCell.h
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import <UIKit/UIKit.h>
#import "Quote.h"

@class QuoteCell;

@protocol QuoteCellDelegate <NSObject>

- (void)didTapFavoriteInCell:(QuoteCell *)cell;

@end

@interface QuoteCell : UICollectionViewCell

@property (nonatomic, weak) id<QuoteCellDelegate> delegate;

- (void)configureWithQuote:(Quote *)quote;

@end
