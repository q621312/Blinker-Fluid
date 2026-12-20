# Screen Awake plugin validation checklist

- [ ] Confirm the exact non-JIT app bundle identifier from the installed IPA.
- [ ] Confirm TrollFools accepts the generated package and injects the dylib.
- [ ] Confirm the overlay appears once (no duplicate windows/buttons).
- [ ] Fresh install: default state is ON and the display does not auto-lock.
- [ ] Toggle OFF: the original iOS auto-lock timeout resumes.
- [ ] Toggle ON again: screen remains awake.
- [ ] Enter and exit Blinker Fluid fullscreen while plugin is ON.
- [ ] Enter and exit fullscreen while plugin is OFF; preserve the browser's
      native fullscreen screen-awake behavior.
- [ ] Background and foreground the app; do not pin the display on while
      backgrounded; restore the saved preference on return.
- [ ] Rotate device and verify the floating control remains reachable.
- [ ] Verify no effect on webpage audio, video, tab switching, or Memory Saver.
- [ ] Test on iOS 16.2 and at least one older supported iOS version.
