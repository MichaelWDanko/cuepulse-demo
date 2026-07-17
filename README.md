# CuePulse for iOS

A lightweight SwiftUI companion for previewing all fourteen CuePulse sounds and haptics, then copying their Swift integration examples.

The Xcode project resolves the public CuePulse `1.0.1` package from GitHub, exactly as an external application would.

## Run on an iPhone

1. Open `CuePulseDemo.xcodeproj` in Xcode.
2. Select the `CuePulseDemo` target, open **Signing & Capabilities**, and choose your team.
3. Connect and trust your iPhone, then enable Developer Mode if the phone requests it.
4. Select your iPhone as the run destination.
5. Press **Run**.

Every cue plays sound. Turn on the small Haptics toggle to add its matching tactile pattern. Core Haptics requires a supported physical iPhone and safely does nothing in the simulator.

## Regenerate the project

The checked-in Xcode project is generated from `project.yml`:

```sh
xcodegen generate
```
