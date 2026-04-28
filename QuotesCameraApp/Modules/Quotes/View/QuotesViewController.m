//
//  QuotesViewController.m
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import "QuotesViewController.h"
#import "QuoteCell.h"
#import "QuotesViewModel.h"
#import "Quote.h"
#import "CameraViewController.h"

@interface QuotesViewController () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, QuoteCellDelegate>

@property (nonatomic, strong) UIActivityIndicatorView *loader;
@property (nonatomic, strong) UILabel *emptyLabel;
@property (nonatomic, strong) QuotesViewModel *viewModel;
@property (nonatomic, strong) UICollectionView *collectionView;

@end

@implementation QuotesViewController

#pragma mark - Lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = @"Quotes";
    [self setupNavigationBar];
    [self setupCollectionView];
    [self setupLoader];
    [self setupEmptyView];
    self.viewModel = [[QuotesViewModel alloc] init];
    __weak typeof(self) weakSelf = self;
    self.viewModel.onStateChange = ^(QuotesState state) {
        [weakSelf renderState:state];
    };
    [self.viewModel fetchQuotes];
}

- (void)setupNavigationBar {
    UIImage *cameraImage = [UIImage systemImageNamed:@"camera"];
    
    UIBarButtonItem *cameraButton = [[UIBarButtonItem alloc] initWithImage:cameraImage
                                                                     style:UIBarButtonItemStylePlain
                                                                    target:self
                                                                    action:@selector(didTapCamera)];
    
    self.navigationItem.rightBarButtonItem = cameraButton;
}

- (void)didTapCamera {
    CameraViewController *cameraVC = [[CameraViewController alloc] init];
    cameraVC.modalPresentationStyle = UIModalPresentationFullScreen;
    [self.navigationController pushViewController:cameraVC animated:YES];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    UICollectionViewFlowLayout *layout = (UICollectionViewFlowLayout *)self.collectionView.collectionViewLayout;
    
    CGFloat horizontalPadding = 12 + 12;
    CGFloat width = self.view.bounds.size.width - horizontalPadding;
    
    layout.estimatedItemSize = CGSizeMake(width, 100);
    layout.itemSize = UICollectionViewFlowLayoutAutomaticSize;
}

#pragma mark - Setup UI

- (void)setupLoader {
    self.loader = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.loader.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.loader];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.loader.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.loader.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];
}

- (void)setupEmptyView {
    self.emptyLabel = [[UILabel alloc] init];
    self.emptyLabel.text = @"No quotes available";
    self.emptyLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyLabel.textColor = [UIColor secondaryLabelColor];
    self.emptyLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.emptyLabel.hidden = YES;
    
    [self.view addSubview:self.emptyLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.emptyLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.emptyLabel.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];
}

- (void)setupCollectionView {
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    
    layout.minimumLineSpacing = 12;
    layout.sectionInset = UIEdgeInsetsMake(12, 12, 12, 12);
    
    
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    
    [self.collectionView registerClass:[QuoteCell class] forCellWithReuseIdentifier:@"QuoteCell"];
    
    self.collectionView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.collectionView];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.collectionView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.collectionView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.collectionView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.collectionView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];
}


#pragma mark - UICollectionView DataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView
     numberOfItemsInSection:(NSInteger)section {
    return self.viewModel.quotes.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView
                          cellForItemAtIndexPath:(NSIndexPath *)indexPath {

    QuoteCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"QuoteCell"
                                                                forIndexPath:indexPath];

    Quote *quote = self.viewModel.quotes[indexPath.item];

    NSLog(@"Binding cell: %@", quote.quoteText);

    [cell configureWithQuote:quote];
    cell.delegate = self;
    return cell;
}

- (void)didTapFavoriteInCell:(QuoteCell *)cell {

    NSIndexPath *indexPath = [self.collectionView indexPathForCell:cell];

    if (!indexPath) return;

    // 1️⃣ Update ViewModel
    [self.viewModel toggleFavoriteAtIndex:indexPath.item];

    // 2️⃣ Reload ONLY this cell
    [self.collectionView reloadItemsAtIndexPaths:@[indexPath]];
}

#pragma mark - UICollectionView Delegate FlowLayout

- (void)renderState:(QuotesState)state {
    
    switch (state) {
            
        case QuotesStateLoading:
            self.collectionView.hidden = YES;
            self.emptyLabel.hidden = YES;
            [self.loader startAnimating];
            break;
            
        case QuotesStateLoaded:
            [self.loader stopAnimating];
            self.collectionView.hidden = NO;
            self.emptyLabel.hidden = YES;
            [self.collectionView reloadData];
            break;
            
        case QuotesStateEmpty:
            [self.loader stopAnimating];
            self.collectionView.hidden = YES;
            self.emptyLabel.hidden = NO;
            self.emptyLabel.text = @"No quotes available";
            break;

        case QuotesStateError:
            [self.loader stopAnimating];
            self.collectionView.hidden = YES;
            self.emptyLabel.hidden = NO;
            self.emptyLabel.text = @"Something went wrong";
            break;
            
        default:
            break;
    }
}

@end
