# MISSILE.EXE

Arcade 3D physics flight time-attack for Android. Launch a cartoon rocket,
thread it through neon obstacle courses, and hit the target as fast and as
stylishly as you can.

Original game inspired by the genre of Dumbfire (TitanGameDev); name, assets,
levels, UI, and music are made for this project.

## Status

- **M0 foundation**: Godot 4.7.2 project, terminal/neon foundation scene,
  Sculta-shaped rocket GLB, GitHub Actions Android APK build.
- Next: **M1** — one greybox level with touch steering, camera follow,
  target, timer, and instant restart.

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
