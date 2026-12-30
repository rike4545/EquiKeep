# CONTEXT

Short working state for the next session (person or AI). Read this first (there is no README yet; `CLAUDE.md` has the standing rules).
Keep it under ~40 lines. Update it at the end of every working session. This repo is public: keep this file technical — no credentials, business plans or private notes.

## Current focus
- App Store name is "EquiKeep: Horse Care"; the repo and code still say HorseHQ.

## Decisions locked
- Native ads are back alongside the 320x50 banner (owner decision, December 30, 2026). They load right after consent, a card shows only once its ad is ready, and an unused ad is replaced after 55 minutes (`NativeAds.swift`).
- Banners stay fixed at 320x50 (PR #16).
- Never described as free (PR #14).
- App asks for tracking permission (PR #12); Google SKAdNetwork IDs added (PR #8).

## Verify (run before calling anything done)
```bash
# Build (no signing)
xcodebuild -project "HorseHQ.xcodeproj" -scheme "HorseHQ" \
  -sdk iphonesimulator -destination "generic/platform=iOS Simulator" \
  CODE_SIGNING_ALLOWED=NO build
# Unit tests — pick a simulator id from: xcrun simctl list devices available | grep iPhone
xcodebuild -project "HorseHQ.xcodeproj" -scheme "HorseHQ" \
  -destination "platform=iOS Simulator,id=<UDID>" \
  CODE_SIGNING_ALLOWED=NO -only-testing:"HorseHQTests" test
```
Expected: `** BUILD SUCCEEDED **` and `** TEST SUCCEEDED **`. UI tests are not part of this check — say so rather than implying they passed. Simulator ads are Google test ads; production serving needs a release-like device build checked with Ad Inspector.

## Open questions / deferred
- Open PRs #1 (rebrand to EquiKeep) and #2 (EquiKeep iOS 27 modernization): merge, rework or close?
- Check both PRs against the banner-only / never-free rules before merging.

## Pick up here
Decide the EquiKeep rebrand PRs (#1, #2).

_Last updated: 2026-12-06_
