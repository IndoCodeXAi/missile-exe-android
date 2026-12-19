# MISSILE.EXE

Arcade 3D physics flight time-attack for Android. Launch a cartoon rocket,
thread it through bright low-poly obstacle courses, and hit the target as fast and as
stylishly as you can.

Original game inspired by the genre of Dumbfire (TitanGameDev); name, assets,
levels, UI, and music are made for this project.

## Status

- **M0 foundation** (done): Godot 4.7.2 project, bright daylight low-poly scene,
  rocket GLB, GitHub Actions Android APK build proven green.
- **M1 greybox flight**: one obstacle course, touch joystick steering
  (camera-relative), chase camera, target ring, timer, instant restart
  on crash. Tap to launch, drag to steer, hit the orange target.
- Next: **M2** — boost + drag chute abilities and basic style points.

See `docs/SPEC.md` for the game specification and `docs/WORKFLOW.md` for the
development workflow (Indonesian).

## Build

Every push to `main` builds an installable debug APK in GitHub Actions
(`.github/workflows/android.yml`) and uploads it as the
`missile-exe-android` artifact. It is a native Android app, not a WebView.

Signing: see `docs/SIGNING.md`. Set the fixed keystore secrets before M1 so
new builds install over old ones without losing save data.

## Layout

- `scenes/` — Godot scenes and GDScript
- `assets/models/` — GLB models used by the game
- `assets-src/sculta/` — Sculta source scripts for models
- `tools/` — asset generation and project validation scripts
- `docs/` — spec, workflow, signing notes
