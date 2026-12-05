# Clearspace

Storage-aware cleanup assistant for Android. Part of Anis Soltani's nine-app local-first suite.

## What it does
- Storage dashboard: used / free / total, media breakdown, downloads footprint
- Large files: biggest media on the device
- Duplicate detection: exact (size + SHA-256) and similar (aHash perceptual) photo/video groups
- Screenshots and old downloads buckets
- Review before delete: grid review, keep-newest suggestion, explicit confirmation, Android system delete dialog (photo picker / MediaStore createDeleteRequest)
- Storage history: scans and cleanups logged locally

## Principles
- Local-first: no accounts, no servers, no analytics, no ads
- Never auto-deletes; nothing is removed without the user's selection + OS confirmation
- v1 uses MediaStore / scoped storage only — no MANAGE_EXTERNAL_STORAGE (Play policy)
- No fake "virus scan" or "RAM boost" claims

## Tech
- Flutter, Android-only (minSdk 23, targetSdk 34)
- photo_manager (MediaStore), permission_handler, shared_preferences, image, crypto
- MethodChannel `clearspace/storage` for StatFs totals
- EN / AR (RTL) / FR; Inter + IBM Plex Sans Arabic, IBM Plex Mono for figures
- Brand: graphite `#2E3234`, teal `#6FB7AE`, off-white `#F4F3EE`

## Build
CI: `.github/workflows/build.yml` regenerates the Flutter android/ scaffolding, overlays `android-custom/` (manifest with media permissions, adaptive icons, Kotlin MainActivity), runs unit tests and builds split debug APKs, publishing them on a `v0.1.0-debug` prerelease.
