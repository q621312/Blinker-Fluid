# Screen Awake plugin validation checklist

## Build and injection
- [ ] Build with Theos for arm64/arm64e.
- [ ] Inspect the package and confirm the dylib is installed at the expected
      rootless MobileSubstrate DynamicLibraries path.
- [ ] Confirm the installed non-JIT IPA's bundle identifier and select the
      correct Blinker Fluid process in TrollFools.
- [ ] Confirm TrollFools injects the dylib without launch failure.

## Native Settings UI
- [ ] Open Settings and confirm a separate “Keep Screen Awake” row appears
      under DISPLAY.
- [ ] Confirm it does not replace or rename website-level “Keep Tab Active”.
- [ ] Confirm the subtitle shows On/Off and updates immediately.
- [ ] Open other BlinkListVC lists (tabs, history, bookmarks) and confirm no
      extra row appears.

## Runtime behavior
- [ ] Fresh install: default state is ON and the display does not auto-lock.
- [ ] Toggle OFF: the original iOS auto-lock timeout resumes.
- [ ] Toggle ON again: screen remains awake.
- [ ] Enter and exit Blinker Fluid fullscreen with plugin ON and OFF; preserve
      the browser's native fullscreen/kiosk screen-awake behavior.
- [ ] Background and foreground the app; do not pin the display on while
      backgrounded; restore the saved preference on return.
- [ ] Test with Low Power Mode enabled.
- [ ] Verify no effect on webpage audio, video, tab switching, or Memory Saver.
- [ ] Test on iOS 16.2 and at least one other supported iOS version.
