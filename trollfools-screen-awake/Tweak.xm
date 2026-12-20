#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString *const kEnabledKey = @"Q621312.BlinkerScreenAwake.Enabled";
static BOOL g_enabled = YES;
static BOOL g_nativeRequestedIdleTimerDisabled = NO;
static BOOL g_applyingIdleTimerValue = NO;
static BOOL g_initialized = NO;

@interface BSAOverlayController : NSObject
@property(nonatomic, strong) UIButton *button;
@property(nonatomic, weak) UIWindow *hostWindow;
@end

@implementation BSAOverlayController

- (void)updateButton {
  if (!self.button) return;
  NSString *symbol = g_enabled ? @"sun.max.fill" : @"sun.max";
  if (@available(iOS 13.0, *)) {
    UIImage *image = [UIImage systemImageNamed:symbol];
    [self.button setImage:image forState:UIControlStateNormal];
  } else {
    [self.button setTitle:g_enabled ? @"ON" : @"OFF"
                 forState:UIControlStateNormal];
  }
  self.button.backgroundColor =
      g_enabled ? [UIColor colorWithRed:0.95 green:0.58 blue:0.12 alpha:0.94]
                : [UIColor colorWithWhite:0.16 alpha:0.78];
  self.button.accessibilityLabel =
      g_enabled ? @"Screen awake enabled" : @"Screen awake disabled";
  self.button.accessibilityHint = @"Double tap to toggle screen awake";
}

- (void)toggle:(id)sender {
  g_enabled = !g_enabled;
  [[NSUserDefaults standardUserDefaults] setBool:g_enabled forKey:kEnabledKey];
  [self updateButton];
  [self applyEffectiveIdleTimerState];
}

- (void)applyEffectiveIdleTimerState {
  UIApplication *app = UIApplication.sharedApplication;
  BOOL desired = (g_enabled || g_nativeRequestedIdleTimerDisabled);
  g_applyingIdleTimerValue = YES;
  app.idleTimerDisabled = desired;
  g_applyingIdleTimerValue = NO;
}

- (void)installInWindow:(UIWindow *)window {
  if (!window || self.hostWindow == window) return;
  [self.button removeFromSuperview];
  self.hostWindow = window;

  UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
  button.frame = CGRectMake(0, 0, 42, 42);
  button.layer.cornerRadius = 21;
  button.layer.masksToBounds = YES;
  button.tintColor = UIColor.whiteColor;
  button.accessibilityTraits |= UIAccessibilityTraitButton;
  [button addTarget:self action:@selector(toggle:)
   forControlEvents:UIControlEventTouchUpInside];
  [window addSubview:button];
  self.button = button;
  [self updateButton];

  CGFloat right = MAX(12.0, window.safeAreaInsets.right + 12.0);
  CGFloat top = MAX(72.0, window.safeAreaInsets.top + 14.0);
  button.frame = CGRectMake(window.bounds.size.width - right - 42.0,
                            top, 42.0, 42.0);
  button.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin |
                            UIViewAutoresizingFlexibleBottomMargin;
}

@end

static BSAOverlayController *g_overlay;

static void BSAInstallOverlay(void) {
  if (!NSThread.isMainThread) {
    dispatch_async(dispatch_get_main_queue(), ^{ BSAInstallOverlay(); });
    return;
  }
  UIApplication *app = UIApplication.sharedApplication;
  UIWindow *window = nil;
  if (@available(iOS 13.0, *)) {
    for (UIScene *scene in app.connectedScenes) {
      if (![scene isKindOfClass:UIWindowScene.class] ||
          scene.activationState != UISceneActivationStateForegroundActive) {
        continue;
      }
      for (UIWindow *candidate in ((UIWindowScene *)scene).windows) {
        if (candidate.isKeyWindow) { window = candidate; break; }
      }
      if (window) break;
    }
  }
  if (!window) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    window = app.keyWindow;
#pragma clang diagnostic pop
  }
  if (!window) {
    for (UIWindow *candidate in app.windows) {
      if (!candidate.hidden && candidate.windowLevel == UIWindowLevelNormal) {
        window = candidate;
        break;
      }
    }
  }
  if (!window) return;
  if (!g_overlay) g_overlay = [BSAOverlayController new];
  [g_overlay installInWindow:window];
  [g_overlay applyEffectiveIdleTimerState];
}

%hook UIApplication

- (void)setIdleTimerDisabled:(BOOL)disabled {
  if (g_applyingIdleTimerValue) {
    %orig(disabled);
    return;
  }
  // Preserve Blinker Fluid's own fullscreen/kiosk request. The plugin's
  // preference is an independent OR condition, not a replacement.
  g_nativeRequestedIdleTimerDisabled = disabled;
  %orig(g_enabled || g_nativeRequestedIdleTimerDisabled);
}

%end

%ctor {
  @autoreleasepool {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    if ([defaults objectForKey:kEnabledKey] == nil) {
      g_enabled = YES;  // First install defaults to ON.
      [defaults setBool:YES forKey:kEnabledKey];
    } else {
      g_enabled = [defaults boolForKey:kEnabledKey];
    }

    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center addObserverForName:UIApplicationDidBecomeActiveNotification
                        object:nil
                         queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *note) {
      BSAInstallOverlay();
    }];
    [center addObserverForName:UIApplicationDidEnterBackgroundNotification
                        object:nil
                         queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *note) {
      // iOS controls the display while the app is backgrounded. Keep the
      // preference, but do not try to keep a background app's display awake.
      g_applyingIdleTimerValue = YES;
      UIApplication.sharedApplication.idleTimerDisabled = NO;
      g_applyingIdleTimerValue = NO;
    }];

    dispatch_async(dispatch_get_main_queue(), ^{
      BSAInstallOverlay();
    });
  }
}
