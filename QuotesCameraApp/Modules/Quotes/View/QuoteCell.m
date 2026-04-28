//
//  QuoteCell.m
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import "QuoteCell.h"

@interface QuoteCell ()

@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UIView *colorBar;
@property (nonatomic, strong) UILabel *quoteLabel;
@property (nonatomic, strong) UILabel *authorLabel;
@property (nonatomic, strong) UIButton *favButton;
@property (nonatomic, strong) Quote *quote;

@end

@implementation QuoteCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.quoteLabel.preferredMaxLayoutWidth = CGRectGetWidth(self.quoteLabel.frame);
    self.colorBar.layer.cornerRadius = 8; // match card radius
    self.colorBar.layer.masksToBounds = YES;
    
    if (@available(iOS 11.0, *)) {
        self.colorBar.layer.maskedCorners =
        kCALayerMinXMinYCorner | kCALayerMinXMaxYCorner;
    }
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.quoteLabel.text = nil;
    self.authorLabel.text = nil;
    [self.favButton setTitle:@"" forState:UIControlStateNormal];
}

- (UICollectionViewLayoutAttributes *)preferredLayoutAttributesFittingAttributes:(UICollectionViewLayoutAttributes *)layoutAttributes {
    [self setNeedsLayout];
    [self layoutIfNeeded];
    CGSize size = [self.contentView systemLayoutSizeFittingSize:UILayoutFittingCompressedSize];
    CGRect frame = layoutAttributes.frame;
    frame.size.height = ceil(size.height);
    layoutAttributes.frame = frame;
    return layoutAttributes;
}

- (void)setupUI {

    // Card View
    self.cardView = [[UIView alloc] init];
    self.cardView.backgroundColor = [UIColor whiteColor];
    self.cardView.layer.cornerRadius = 12;
    self.cardView.layer.shadowColor = UIColor.blackColor.CGColor;
    self.cardView.layer.shadowOpacity = 0.1;
    self.cardView.layer.shadowRadius = 6;
    self.cardView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.cardView];

    // Color Bar
    self.colorBar = [[UIView alloc] init];
    self.colorBar.translatesAutoresizingMaskIntoConstraints = NO;
    [self.cardView addSubview:self.colorBar];

    // Quote Label
    self.quoteLabel = [[UILabel alloc] init];
    self.quoteLabel.numberOfLines = 0;
    self.quoteLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    self.quoteLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.cardView addSubview:self.quoteLabel];

    // Author Label
    self.authorLabel = [[UILabel alloc] init];
    self.authorLabel.font = [UIFont italicSystemFontOfSize:14];
    self.authorLabel.textColor = self.quote.themeColor;
    self.authorLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.cardView addSubview:self.authorLabel];

    // Favorite Button
    self.favButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.favButton setTitle:@"" forState:UIControlStateNormal];
    self.favButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.favButton addTarget:self action:@selector(favButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.favButton];

    [self setupConstraints];
}

- (void)setupConstraints {
    
    [NSLayoutConstraint activateConstraints:@[
        
        // Card
        [self.cardView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:8],
        [self.cardView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-8],
        [self.cardView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [self.cardView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
        
        // Color bar
        [self.colorBar.leadingAnchor constraintEqualToAnchor:self.cardView.leadingAnchor],
        [self.colorBar.topAnchor constraintEqualToAnchor:self.cardView.topAnchor],
        [self.colorBar.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor],
        [self.colorBar.widthAnchor constraintEqualToConstant:6],
        
        // Favorite Button (FIXED)
        [self.favButton.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:12],
        [self.favButton.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12],
        [self.favButton.widthAnchor constraintEqualToConstant:24],
        [self.favButton.heightAnchor constraintEqualToConstant:24],
        
        // Quote Label
        [self.quoteLabel.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:12],
        [self.quoteLabel.leadingAnchor constraintEqualToAnchor:self.cardView.leadingAnchor constant:12],
        [self.quoteLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-44],
        
        // Author Label
        [self.authorLabel.topAnchor constraintEqualToAnchor:self.quoteLabel.bottomAnchor constant:8],
        [self.authorLabel.leadingAnchor constraintEqualToAnchor:self.quoteLabel.leadingAnchor],
        [self.authorLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12],
        [self.authorLabel.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-12],
    ]];
}

- (void)configureWithQuote:(Quote *)quote {

    self.quoteLabel.text = quote.quoteText;
    self.authorLabel.text = quote.author;
    UIImage *image;
    if (quote.isFavorite) {
        image = [[UIImage systemImageNamed:@"heart.fill"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    } else {
        image = [[UIImage systemImageNamed:@"heart"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    }
    [self.favButton setImage:image forState:UIControlStateNormal];
    self.favButton.tintColor = quote.themeColor;
    self.colorBar.backgroundColor = quote.themeColor;
    self.authorLabel.textColor = quote.themeColor;
}

- (void)favButtonTapped {
    if ([self.delegate respondsToSelector:@selector(didTapFavoriteInCell:)]) {
        [self.delegate didTapFavoriteInCell:self];
    }
}

- (void)favTapped {

    self.quote.isFavorite = !self.quote.isFavorite;
    [self updateFavUI];
}

- (void)updateFavUI {

    UIImage *image;

    if (self.quote.isFavorite) {
        image = [UIImage systemImageNamed:@"heart.fill"];
    } else {
        image = [UIImage systemImageNamed:@"heart"];
    }

    [self.favButton setImage:image forState:UIControlStateNormal];
}

- (UIColor *)randomColor {

    NSArray *colors = @[
        UIColor.systemBlueColor,
        UIColor.systemGreenColor,
        UIColor.systemPinkColor,
        UIColor.systemOrangeColor
    ];

    return colors[arc4random_uniform((uint32_t)colors.count)];
}



@end
