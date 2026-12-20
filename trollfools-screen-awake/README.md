# Blinker Fluid Screen Awake (TrollFools)

An independent TrollFools-injected tweak for the non-JIT Blinker Fluid app.

## Intended behavior

- First install defaults to **ON**.
- A small floating sun button toggles screen-awake on/off.
- The preference is stored in the app's standard user defaults.
- The tweak hooks `UIApplication.setIdleTimerDisabled:` and combines its own
  preference with Blinker Fluid's native fullscreen/kiosk request. It must not
  break the browser's existing fullscreen behavior.
- When Blinker Fluid goes to the background, the tweak allows iOS to manage
  display sleep; the saved preference is reapplied when the app becomes active.
- It does not modify Blink, V8, Memory Saver, or the existing website-level
  “Keep Tab Active” feature.

## Build

Requires Theos, an iOS SDK, and theos-jailed/rootless packaging support as
appropriate for the target device.

```sh
make clean package
```

Import the resulting package into TrollFools and inject it into Blinker Fluid.
The package is a standalone tweak; it does not require rebuilding the browser.

## Important validation status

This is an initial implementation scaffold. It has **not** yet been compiled
or tested on-device. Before calling it release-ready, verify the target
bundle/process filter, Theos packaging mode, TrollFools injection, launch
stability, foreground/background transitions, fullscreen interaction, and
manual auto-lock restoration after toggling OFF.
