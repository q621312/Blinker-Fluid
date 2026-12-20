#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// Blinker Fluid's native settings list is implemented by BlinkListVC in
// shell_platform_delegate_ios.mm. Hooking that list lets the tweak add one
// genuine Settings row without changing the browser or Chromium sources.

static NSString *const kEnabledKey = @"Q621312.BlinkerScreenAwake.Enabled";
static BOOL g_enabled = YES;
static BOOL g_nativeRequestedIdleTimerDisabled = NO;
static BOOL g_applyingIdleTimerValue = NO;

@interface BlinkListVC : UITableViewController
@property(nonatomic, strong) NSMutableArray<NSString *> *titles;
@property(nonatomic, strong) NSMutableArray<NSString *> *subtitles;
@property(nonatomic, strong) NSArray<NSString *> *imageNames;
@property(nonatomic, strong) NSArray *rowImages;
@property(nonatomic, strong) NSArray<NSString *> *sectionTitles;
@property(nonatomic, strong) NSArray<NSNumber *> *sectionStarts;
@property(nonatomic, strong) NSArray *titleColors;
@property(nonatomic, copy) void (^onSelect)(NSInteger);
@end

static NSString *BSAStateTitle(void) {
  return g_enabled ? @"On" : @"Off";
}

static void BSAApplyIdleTimerState(void) {
  UIApplication *app = UIApplication.sharedApplication;
  // Keep Blinker Fluid's own fullscreen/kiosk request independent. The
  // plugin adds a second reason to disable idle sleep; it never cancels the
  // browser's native fullscreen request.
  BOOL desired = g_enabled || g_nativeRequestedIdleTimerDisabled;
  g_applyingIdleTimerValue = YES;
  app.idleTimerDisabled = desired;
  g_applyingIdleTimerValue = NO;
}

static void BSAToggle(void) {
  g_enabled = !g_enabled;
  [NSUserDefaults.standardUserDefaults setBool:g_enabled forKey:kEnabledKey];
  BSAApplyIdleTimerState();
}

%hook UIApplication

- (void)setIdleTimerDisabled:(BOOL)disabled {
  if (g_applyingIdleTimerValue) {
    %orig(disabled);
    return;
  }

  // Remember the app's own request (fullscreen / kiosk) before combining it
  // with the user's independent screen-awake preference.
  g_nativeRequestedIdleTimerDisabled = disabled;
  %orig(g_enabled || g_nativeRequestedIdleTimerDisabled);
}

%end

%hook BlinkListVC

- (void)viewDidLoad {
  %orig;

  // Match the actual v0.3.2 Settings screen, not merely any BlinkListVC
  // with 22 rows. Its five section starts and first SF Symbols form a
  // structural fingerprint; the main menu and other lists do not match it.
  NSArray<NSNumber *> *expectedSectionStarts =
      @[ @0, @6, @18, @20, @21 ];
  BOOL isSettingsList =
      self.titles.count == 22 &&
      self.subtitles.count == 22 &&
      self.imageNames.count == 22 &&
      self.rowImages.count == 22 &&
      self.titleColors.count == 22 &&
      self.sectionTitles.count == 5 &&
      [self.sectionStarts isEqualToArray:expectedSectionStarts] &&
      [self.imageNames[0] isEqualToString:@"magnifyingglass"] &&
      [self.imageNames[1] isEqualToString:@"circle.lefthalf.filled"] &&
      [self.imageNames[2]
          isEqualToString:@"rectangle.bottomthird.inset.filled"];
  if (!isSettingsList ||
      [self.titles containsObject:@"Keep Screen Awake"]) {
    return;
  }

  NSInteger row = (NSInteger)self.titles.count;
  [self.titles addObject:@"Keep Screen Awake"];
  [self.subtitles addObject:BSAStateTitle()];

  NSMutableArray *icons = [self.imageNames mutableCopy] ?: [NSMutableArray array];
  [icons addObject:@"sun.max.fill"];
  self.imageNames = icons;

  NSMutableArray *images = [self.rowImages mutableCopy] ?: [NSMutableArray array];
  [images addObject:[NSNull null]];
  self.rowImages = images;

  NSMutableArray *colors = [self.titleColors mutableCopy] ?: [NSMutableArray array];
  [colors addObject:[NSNull null]];
  self.titleColors = colors;

  NSMutableArray *sectionNames = [self.sectionTitles mutableCopy] ?: [NSMutableArray array];
  [sectionNames addObject:@"DISPLAY"];
  self.sectionTitles = sectionNames;

  NSMutableArray *sectionIndexes = [self.sectionStarts mutableCopy] ?: [NSMutableArray array];
  [sectionIndexes addObject:@(row)];
  self.sectionStarts = sectionIndexes;

  __weak BlinkListVC *weakList = self;
  void (^previousHandler)(NSInteger) = [self.onSelect copy];
  self.onSelect = ^(NSInteger selectedRow) {
    if (selectedRow == row) {
      BSAToggle();
      __strong BlinkListVC *list = weakList;
      if (list && row < (NSInteger)list.subtitles.count) {
        list.subtitles[row] = BSAStateTitle();
        [list.tableView reloadData];
      }
      return;
    }
    if (previousHandler) previousHandler(selectedRow);
  };

  [self.tableView reloadData];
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
      BSAApplyIdleTimerState();
    }];

    [center addObserverForName:UIApplicationDidEnterBackgroundNotification
                        object:nil
                         queue:NSOperationQueue.mainQueue
                    usingBlock:^(NSNotification *note) {
      // Do not try to keep the display awake while the app is backgrounded.
      g_applyingIdleTimerValue = YES;
      UIApplication.sharedApplication.idleTimerDisabled = NO;
      g_applyingIdleTimerValue = NO;
    }];

    dispatch_async(dispatch_get_main_queue(), ^{
      BSAApplyIdleTimerState();
    });
  }
}
