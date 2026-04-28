//
//  CameraViewController.m
//  QuotesCameraApp
//
//  Created by gokul gokul on 28/04/26.
//

#import "CameraViewController.h"
#import "PreviewViewController.h"
@import AVFoundation;

@interface CameraViewController () <AVCapturePhotoCaptureDelegate>

// Capture session
@property (nonatomic, strong) AVCaptureSession *session;

// Camera input
@property (nonatomic, strong) AVCaptureDeviceInput *videoInput;

// Preview layer
@property (nonatomic, strong) AVCaptureVideoPreviewLayer *previewLayer;

// Dedicated queue (IMPORTANT)
@property (nonatomic, strong) dispatch_queue_t sessionQueue;

@property (nonatomic, strong) AVCapturePhotoOutput *photoOutput;

@property (nonatomic, strong) UIButton *captureButton;

@end

@implementation CameraViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    [self setupCaptureButton];
    self.sessionQueue = dispatch_queue_create("com.app.camera.session", DISPATCH_QUEUE_SERIAL);
    [self checkCameraPermission];
    
}

- (void)setupCaptureButton {
    self.captureButton = [UIButton buttonWithType:UIButtonTypeSystem];
    
    self.captureButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.captureButton.backgroundColor = [UIColor whiteColor];
    self.captureButton.layer.cornerRadius = 35;
    
    [self.captureButton addTarget:self
                           action:@selector(didTapCapture)
                 forControlEvents:UIControlEventTouchUpInside];
    
    [self.view addSubview:self.captureButton];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.captureButton.widthAnchor constraintEqualToConstant:70],
        [self.captureButton.heightAnchor constraintEqualToConstant:70],
        [self.captureButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.captureButton.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-20]
    ]];
}

- (void)didTapCapture {
    AVCapturePhotoSettings *settings = [AVCapturePhotoSettings photoSettings];
    
    // Flash mode (optional for now)
    if ([self.videoInput.device hasFlash]) {
        settings.flashMode = AVCaptureFlashModeAuto;
    }
    
    [self.photoOutput capturePhotoWithSettings:settings delegate:self];
}

- (void)checkCameraPermission {
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    
    switch (status) {
        case AVAuthorizationStatusAuthorized:
            [self setupSession];
            break;
            
        case AVAuthorizationStatusNotDetermined: {
            [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo
                                     completionHandler:^(BOOL granted) {
                if (granted) {
                    dispatch_async(self.sessionQueue, ^{
                        [self setupSession];
                    });
                }
            }];
            break;
        }
            
        case AVAuthorizationStatusDenied:
        case AVAuthorizationStatusRestricted:
            [self showPermissionDeniedAlert];
            break;
    }
}

- (void)setupSession {
    self.session = [[AVCaptureSession alloc] init];
    self.session.sessionPreset = AVCaptureSessionPresetPhoto;
    
    NSError *error = nil;
    
    AVCaptureDevice *camera = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    
    self.videoInput = [AVCaptureDeviceInput deviceInputWithDevice:camera error:&error];
    
    if (error) {
        NSLog(@"Input error: %@", error.localizedDescription);
        return;
    }
    
    if ([self.session canAddInput:self.videoInput]) {
        [self.session addInput:self.videoInput];
    }
    
    // ✅ ADD PHOTO OUTPUT
    self.photoOutput = [[AVCapturePhotoOutput alloc] init];
    
    if ([self.session canAddOutput:self.photoOutput]) {
        [self.session addOutput:self.photoOutput];
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self setupPreview];
    });
}

- (void)setupPreview {
    self.previewLayer = [AVCaptureVideoPreviewLayer layerWithSession:self.session];
    self.previewLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    self.previewLayer.frame = self.view.bounds;
    
    [self.view.layer addSublayer:self.previewLayer];
    [self.view bringSubviewToFront:self.captureButton];
    [self startSession];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    dispatch_async(self.sessionQueue, ^{
        if (!self.session.isRunning) {
            [self.session startRunning];
        }
    });
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    dispatch_async(self.sessionQueue, ^{
        if (self.session.isRunning) {
            [self.session stopRunning];
        }
    });
}

- (void)startSession {
    dispatch_async(self.sessionQueue, ^{
        if (!self.session.isRunning) {
            [self.session startRunning];
        }
    });
}

- (void)showPermissionDeniedAlert {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Camera Access Denied"
                                                                       message:@"Please enable camera access in Settings."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *settingsAction = [UIAlertAction actionWithTitle:@"Settings"
                                                                style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * _Nonnull action) {
            NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if ([[UIApplication sharedApplication] canOpenURL:url]) {
                [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
            }
        }];
        
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel"
                                                              style:UIAlertActionStyleCancel
                                                            handler:nil];
        
        [alert addAction:settingsAction];
        [alert addAction:cancelAction];
        
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (void)captureOutput:(AVCapturePhotoOutput *)output
didFinishProcessingPhoto:(AVCapturePhoto *)photo
               error:(NSError *)error {
    
    if (error) {
        NSLog(@"Capture error: %@", error.localizedDescription);
        return;
    }
    
    NSData *imageData = [photo fileDataRepresentation];
    UIImage *image = [UIImage imageWithData:imageData];
    
    if (!image) {
        NSLog(@"Failed to create image");
        return;
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        PreviewViewController *previewVC = [[PreviewViewController alloc] initWithImage:image];
        [self.navigationController pushViewController:previewVC animated:YES];
    });
}

@end
