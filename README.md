# ITz iOS

Native iOS client for ITz, built on [TDLib](https://github.com/tdlib/td).

Phase B: a reproducible, iOS-only TDLib build on GitHub Actions, plus a minimal
Swift app that proves the library links and authorises a real Telegram account.

## Pinned TDLib

    e7ac61dd69409c31b3c8c7367b33b07eecce701f

TDLib 1.8.71. Pinned by commit SHA because upstream release tags stop at v1.8.0.
The build fetches exactly this commit; nothing is built from a moving branch.

## What the workflow does

`.github/workflows/ios-build.yml`, two jobs on `macos-15`:

1. **TDLib XCFramework** - installs `gperf` and `cmake`, checks out the pinned
   commit, builds OpenSSL for iOS device and simulator, builds TDLib for
   `arm64` device and `arm64 + x86_64` simulator, assembles
   `libtdjson.xcframework`, validates it with `lipo`, caches it.
2. **ITz app** - restores the cache, generates the Xcode project with XcodeGen,
   builds the app for the simulator with code signing disabled, uploads the
   `.app` as an artifact.

A cold run takes roughly 60 to 120 minutes. Warm runs reuse the cache and take
a few minutes.

## Running it from a phone

1. Open the repository on github.com in Safari.
2. Tap **Actions**, then **iOS Build** in the left list.
3. Tap **Run workflow**, keep the branch `main`, tap **Run workflow**.
4. Open the run to watch the two jobs. Tap a job, then a step, to read its log.

Tick `force_rebuild_tdlib` only when the cached TDLib is stale or suspect.

## Credentials

Telegram credentials never enter this repository. They are read from the
`TD_API_ID` and `TD_API_HASH` build settings, which default to placeholders in
`ios/project.yml`.

To use real credentials, add them as repository secrets:

**Settings > Secrets and variables > Actions > New repository secret**

- `TD_API_ID`
- `TD_API_HASH`

The current workflow builds unsigned for the simulator and does not need them.
A signed device or TestFlight build passes them to `xcodebuild` as build
settings; GitHub masks secret values in logs automatically.

Never commit an `.xcconfig` containing real credentials.

## Artifacts

Each run publishes two artifacts, downloadable from the run page:

- `tdlib-xcframework` - `libtdjson.xcframework` plus the C headers.
- `itz-app-simulator` - `ITz-simulator.zip`, the unsigned simulator app.

**The simulator build cannot be installed on a real iPhone.** It proves the
toolchain, the TDLib link and the app compile. Installing on a device needs
signing, which is the next phase.

## Local build (needs a Mac)

    brew install gperf cmake xcodegen

    git init tdlib-src
    cd tdlib-src
    git remote add origin https://github.com/tdlib/td.git
    git fetch --depth 1 origin e7ac61dd69409c31b3c8c7367b33b07eecce701f
    git checkout e7ac61dd69409c31b3c8c7367b33b07eecce701f
    cd ..

    export PATCH="$(pwd)/tdlib-src/example/ios/Python-Apple-support.patch"
    sh scripts/tdlib/build-openssl-ios.sh

    export TD_SRC="$(pwd)/tdlib-src"
    sh scripts/tdlib/build-ios.sh

    mkdir -p ios/vendor/tdlib
    cp -R dist/libtdjson.xcframework ios/vendor/tdlib/
    cp -R dist/include ios/vendor/tdlib/

    cd ios
    xcodegen generate
    xcodebuild -project ITz.xcodeproj -scheme ITz \
      -destination 'generic/platform=iOS Simulator' \
      CODE_SIGNING_ALLOWED=NO build

## Layout

    scripts/tdlib/build-openssl-ios.sh   OpenSSL for device and simulator
    scripts/tdlib/build-ios.sh           TDLib XCFramework, iOS only
    ios/project.yml                      XcodeGen definition
    ios/ITz/ITz-Bridging-Header.h        td_json_client.h for Swift
    ios/ITz/TDLib/TDLibClient.swift      serial receiver, @extra correlation
    ios/ITz/TDLib/TelegramSession.swift  auth state machine
    ios/ITz/Support/Keychain.swift       database encryption key
    ios/ITz/UI/                          SwiftUI screens
    ios/NOTICE.md                        licenses

## Limits of this phase

- The app links and compiles; it has not yet been run against a real account
  in CI, because CI holds no Telegram credentials by design.
- Only the login flow and a connected state exist. Chats, messages, media,
  groups, channels and bots are later phases.
- The TDLib database key lives in the Keychain. Deleting the app deletes the
  session, which is intended.
