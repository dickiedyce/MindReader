# Handoff — MindReader

_Last updated: 2026-12-08 (session: macOS 27 modernization, HouseStyle, releases 0.2.0–0.2.2)_

## State

- **Version:** `0.2.2` (build 4) — tagged `v0.2.2`, pushed, GitHub release published.
- **Deployed:** `/Applications/MindReader.app` — verified `0.2.2 / 4`, valid signature.
- **Tests:** 47/47 pass (1 intentional skip: `VisionOCRExtractorTests.testExtractsTextFromRasterImage`, which skips when the system Vision OCR model is unavailable).
- **Toolchain:** Swift 6 language mode (`SWIFT_VERSION = 6` in `project.yml`). Builds clean.
- **HouseStyle:** adopted — Settings UI is built from the shared `HouseStyle` package (`https://github.com/dickiedyce/HouseStyle`, resolves to 0.2.2).

### Shipped this session
- macOS 27 modernization: Swift 6–ready concurrency, `.fileImporter`/`.dropDestination`, in-process Quick Look, App Intents, global hotkeys (KeyboardShortcuts), Vision OCR E5 hardening.
- HouseStyle adoption (first app): Settings rebuilt from `SettingsContainer`/`SettingsCard`/`SettingsRow`/`FolderPicker`/`ToggleField`/`ShortcutRow`; "Preferences" → "Settings" (⌘,).
- UI polish: floating fixed-size Settings window, folder picker, clearer Finder tags/comments, menu-style `MenuBarExtra`.
- House-style **About box** ("About MindReader" menu item) via `HouseStyle` `AppAboutInfo`/`AboutView`/`AboutWindowController`.
- Housekeeping: gitignore the XcodeGen-generated `.xcodeproj` (`project.yml` is the source of truth).

## Next

1. **Feature gaps** (see backlog) — the remaining spec §2 work. Biggest and most useful first:
   - Office docs (docx/xlsx/pptx) text extraction
   - EXIF-aware photo naming
   - Audio/video + archive file classes
   - Watch folders / rules engine (design forks parked — auto-apply vs. queue-for-review, rules scope, watch mechanism; see session note)
2. **HouseStyle adoption** in the other apps (Vocoder, Borusa, memotoself) — each has an adoption story in its own devjournal (their sessions own those).

## Gotchas

- **Incremental Release builds can install a stale bundle.** The post-build `Re-sign and Install` step copies from `TARGET_BUILD_DIR`; an incremental Release build may not regenerate `Info.plist` before the install runs, leaving the *previous* version in `/Applications`. **Always `xcodebuild clean build -configuration Release` for a deploy**, then verify the installed `CFBundleShortVersionString`. (The install script does `rm -rf` before `ditto`, so it's the incremental build, not the copy, that's the culprit.)
- **Vision OCR test is environmental.** `testExtractsTextFromRasterImage` skips when the system TextRecognition model is missing its compiled E5 bundle (a known macOS 27 asset issue on this M1). It is *not* a code regression. Don't chase it.
- **`xcodebuild test` occasionally hangs** ("test runner hung before establishing connection") — a flaky xctest-daemon issue. Re-run; not a code problem.
- **KeyboardShortcuts third-party package** is not Swift 6-mode; that's fine (SPM packages keep their own language mode). Don't try to force it.

## Pointers

- **devjournal session note:** `Projects/MindReader/sessions/2026-12-08 MindReader macOS 27 modernization, HouseStyle design system, and releases 0.2.0-0.2.2.md`
- **Backlog:** `Projects/MindReader/backlog.md` (4 open feature-gap items)
- **Design system:** `/Users/dd/Documents/GitHub/HouseStyle` (`STYLE.md` = the house-style spec; `CHANGELOG.md` tracks it)
- **House-style decisions ADR:** `Projects/HouseStyle/adr/ADR-001.md`
- **Releases:** `v0.2.0`, `v0.2.1`, `v0.2.2` on `github.com/dickiedyce/MindReader`
- **Spec:** `private/MindReader-SPEC.md` (gitignored, local)