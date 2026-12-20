# Blinker Fluid Screen Awake (TrollFools)

An independent TrollFools-injected tweak for the non-JIT Blinker Fluid v0.3.2
build. It adds a **Keep Screen Awake** row to the browser's native Settings
list; it does not use the website-level “Keep Tab Active” setting.

## Behavior

- First install defaults to **On**.
- The native Settings row toggles screen-awake On/Off and shows the current
  state in its subtitle.
- The preference is persisted in the app's standard user defaults.
- The tweak hooks `UIApplication.setIdleTimerDisabled:` and combines the
  plugin preference with Blinker Fluid's own fullscreen/kiosk request. Turning
  the plugin Off therefore does not break the browser's native fullscreen
  behavior.
- When Blinker Fluid enters the background, the tweak releases its own
  screen-awake request. The saved preference is reapplied on foreground.
- It does not modify Blink, V8, Memory Saver, or website-level tab activity.

## Build

Requires Theos, an iOS SDK, and rootless package support.

```sh
make clean package
```

Import the generated package into TrollFools and inject it into Blinker Fluid.
The browser itself does not need to be rebuilt.

## Compatibility target

The initial target is the v0.3.2 non-JIT Blinker Fluid app on iOS 16.x. The repository build arguments confirm its bundle identifier is `com.nodesclock.blinkerfluid`; the injection filter is restricted to that bundle and will not target the separate JIT app. The
settings-list hook intentionally checks the known v0.3.2 settings-list shape
(22 original rows) before adding its row. If the browser updates its settings
layout, the guard prevents adding the row to unrelated lists; the hook will
need to be reviewed against the new version.

## Validation status

This is an initial source implementation and has **not** yet been compiled
or tested on-device. Before release, verify the installed app's exact bundle
identifier/process selection in TrollFools, Theos packaging, launch stability,
settings row display, ON/OFF behavior, fullscreen interaction, foreground /
background transitions, and auto-lock restoration.
