# Indian Railways Simulator (Prototype)

A lightweight Godot 4 mobile train-driving prototype for Android. This is an original starter project, not a complete MSTS-scale recreation and not affiliated with Indian Railways.

## Current prototype
- Procedural low-poly track and scenery generated at runtime
- A simple locomotive cab/chase camera
- Throttle, brake, horn and camera controls
- Touch-friendly HUD and basic speed display
- Designed as a performance-conscious starting point for low-end Android devices

## Requirements
- Godot Engine 4.4 or newer
- For Android export: Godot Android export templates and Android SDK/JDK configured

## Run
Open this folder in Godot and run `Main.tscn`.

## Android
The GitHub Actions workflow in `.github/workflows/android-debug.yml` attempts a debug APK export using the Godot Android export template. The exported APK is a development build, not a Play Store release.

## Roadmap
1. Stable driving prototype and Android performance testing
2. Indian locomotive/coach models and authentic sounds (licensed/original assets)
3. Route-by-route scenery, stations, signals and timetables
4. AI traffic, scenarios, save system and online features

A nationwide, fully realistic simulator requires extensive original/licensed 3D assets, route data, sound, testing and staged development.

<!-- Android build retry: export preset is now committed on main. -->
