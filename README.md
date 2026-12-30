# C++ Native Apps (macOS + iOS)

Starter project for native **C++20** apps on macOS and iPhone (iOS Simulator),
built from the command line with low CPU/RAM usage.

## Layout

```
cxx-apps/
├── core/                 # Portable pure C++20 core (shared by both apps)
│   ├── include/hello/hello.hpp
│   └── src/hello.cpp
├── apps/macos/           # Native AppKit app (Objective-C++ UI glue)
├── apps/ios/             # Native UIKit app (Objective-C++ UI glue)
├── tests/hello_test.cpp  # C++ core unit test (runs on macOS host)
├── scripts/              # Low-resource build/run/screenshot scripts
├── build/                # Generated build outputs (ignored by git)
├── CMakeLists.txt
└── Makefile
```

All application logic lives in `core/` as pure C++20. AppKit/UIKit are
Objective-C APIs, so each app has a tiny Objective-C++ entry point that creates
the native window and calls `hello::message()` from the C++ core.

## Commands

```bash
cd ~/Documents/deepseek-harness/default-workspace/cxx-apps

# macOS build + C++ core test + ad-hoc signature
make macos

# Launch macOS app (or: make run-macos)
open build/macos/apps/macos/HelloWorldMac.app

# iOS Simulator build (xcodebuild, no Xcode GUI)
make ios

# Boot a simulator headless, install and launch the iOS app
make run-ios

# Grab a screenshot from the booted simulator
make screenshot-ios

# Stop simulators and remove build outputs
make clean
```

## Low-resource defaults

- No Xcode GUI and no Simulator.app GUI.
- `JOBS=2` by default, and builds run under `nice -n 10`.
- Debug-only single active architecture (`x86_64` simulator on Intel).
- Local `build/` directory with `.metadata_never_index` for Spotlight.
- Incremental builds: do not run `make clean` on every iteration.
- Keep Chrome/live video closed while compiling on 8 GB RAM.

Override resource limits when needed:

```bash
JOBS=1 make macos
JOBS=1 make ios
```

## Verified on this machine (2026-12-30)

- Xcode 26.3 (17C529), macOS SDK 26.2, iOS SDK 26.2, iOS Simulator runtime 26.3.1 (23D8133).
- `HelloWorldMac.app` built, ad-hoc signed, launched and visually verified ("Hello, World!"), ~34 MB RSS at idle.
- `HelloWorldIOS.app` built for the x86_64 iOS Simulator and ad-hoc signed; the `simctl` run is intentionally stopped when the PC becomes loaded.
- Warm incremental builds: macOS ~2.9 s (~10 MB peak RSS), iOS ~8.7 s (~110 MB peak RSS) with `JOBS=2`.
- First headless boot of the iOS Simulator runtime is very heavy on this 8 GB machine (it built the
  simulator dyld shared cache, pushed swap to ~2 GB and load average above 400). Close Chrome and
  other heavy apps before running `make run-ios` for the first time, or use a real iPhone / a
  machine with more RAM. Never run `Simulator.app` GUI just to save resources.
- The runtime dyld shared cache can be built upfront (once) with:
  `xcrun simctl runtime dyld_shared_cache update --all`. It is ~4.7 GB and took ~22 minutes here.
  Even with the cache built, booting iOS 26.3 Simulator while Chrome was open still pushed this 8 GB
  machine into heavy memory pressure and was aborted to keep the PC usable.
- `scripts/run_ios_sim.sh` refuses to boot while Chrome is running on this 8 GB Mac (safety guard).
  Close Chrome first, or override deliberately with `ALLOW_CHROME=1 make run-ios`.
- On this 8 GB Mac, even a fresh Simulator device in its Data Migration phase spawned 125 processes and
  ~6 GB RSS, pushed load average to ~445 and made the machine unresponsive. The script therefore
  refuses by default on <=8 GB RAM (`ALLOW_LOW_RAM=1` to override). Recommended on 8 GB: build with
  `make ios` and run on a real iPhone (no Simulator RAM cost) or use a 16 GB+ Mac / cloud Mac CI.
- A corrupted simulator device can report `Data Migration Failed`; the script now detects it and
  tells you to delete/recreate the device (`xcrun simctl delete <UDID>`).

## Cloud simulator (GitHub Actions)

On this 8 GB Hackintosh, run the Simulator on a free GitHub-hosted macOS runner instead:

1. Create a **public** GitHub repository (public repos get free macOS runner minutes) and push `cxx-apps/`.
2. The workflow `.github/workflows/ios-simulator.yml` runs on every push, or manually from
   **Actions → iOS Simulator (cloud) → Run workflow**.
3. It builds `HelloWorldIOS` for the runner architecture, boots a headless Simulator, installs/launches
   the app, captures `artifacts/hello-ios.png`, and uploads it as the `hello-ios-screenshot` artifact.
4. Download the screenshot from the workflow run's **Artifacts** section (or `gh run download`).

With GitHub CLI, from the project root:

```bash
gh auth login
gh repo create cxx-apps --public --source=. --remote=origin --push
gh workflow run ios-simulator.yml
gh run watch
gh run download --name hello-ios-screenshot --dir artifacts
open artifacts/hello-ios.png
```

Alternative cloud Mac options (paid/account required): Codemagic, MacStadium, AWS EC2 Mac,
CircleCI macOS, or Xcode Cloud with an Apple Developer Program membership.

## Next steps for a real app

- Add C++ sources/headers to `core/` and keep UI glue thin.
- For a physical iPhone build, configure a Development Team + provisioning
  profile in `apps/ios/CMakeLists.txt` (or generate a project) and build with
  `xcodebuild -destination 'generic/platform=iOS' -allowProvisioningUpdates`.
- Keep `JOBS` at 1–2 on this 8 GB machine.
