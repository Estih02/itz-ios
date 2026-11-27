#!/bin/sh
# ITz - iOS-only TDLib XCFramework.
# iOS device arm64 plus iOS simulator arm64 and x86_64.
# Trimmed from tdlib/td example/ios/build.sh at
# e7ac61dd69409c31b3c8c7367b33b07eecce701f. Upstream logic is unchanged;
# only the platform list and the output layout differ.
#
# Requires: Xcode, cmake, gperf. Run build-openssl-ios.sh first.
set -eu

TD_SRC="${TD_SRC:?set TD_SRC to the TDLib checkout}"
OUT="${OUT:-$(pwd)/out}"
DIST="${DIST:-$(pwd)/dist}"
OPENSSL_ROOT="${OPENSSL_ROOT:-$(pwd)/third_party/openssl}"
JOBS="${JOBS:-3}"
IOS_MIN="${IOS_MIN:-16.0}"
SIM_ARCHS="${SIM_ARCHS:-arm64;x86_64}"

abspath () { ( cd "$1" && pwd -P ); }

td_path=$(abspath "$TD_SRC")
mkdir -p "$OUT" "$DIST"
out_path=$(abspath "$OUT")
dist_path=$(abspath "$DIST")

# Generated sources are required because macOS is never built first.
if [ ! -d "$td_path/td/generate/auto" ]; then
  echo "==> generating TDLib source files (needs gperf)"
  mkdir -p "$out_path/native-build"
  (
    cd "$out_path/native-build"
    cmake -DTD_GENERATE_SOURCE_FILES=ON "$td_path"
    cmake --build .
  )
fi

build_slice () {
  slice=$1
  platform=$2
  archs=$3
  build="$out_path/build-$slice"
  install="$out_path/install-$slice"
  openssl="$OPENSSL_ROOT/$slice"

  if [ ! -f "$openssl/lib/libcrypto.a" ]; then
    echo "ERROR: missing $openssl/lib/libcrypto.a - run build-openssl-ios.sh first" >&2
    exit 1
  fi

  rm -rf "$build" "$install"
  mkdir -p "$build" "$install"

  echo "==> cmake $slice ($platform $archs)"
  (
    cd "$build"
    cmake "$td_path" \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_TOOLCHAIN_FILE="$td_path/CMake/iOS.cmake" \
      -DIOS_PLATFORM="$platform" \
      -DIOS_ARCH="$archs" \
      -DIOS_DEPLOYMENT_TARGET="$IOS_MIN" \
      -DOPENSSL_FOUND=1 \
      -DOPENSSL_CRYPTO_LIBRARY="$openssl/lib/libcrypto.a" \
      -DOPENSSL_SSL_LIBRARY="$openssl/lib/libssl.a" \
      -DOPENSSL_INCLUDE_DIR="$openssl/include" \
      -DOPENSSL_LIBRARIES="$openssl/lib/libcrypto.a;$openssl/lib/libssl.a" \
      -DCMAKE_INSTALL_PREFIX="$install"
  )

  echo "==> build $slice"
  ( cd "$build" && ZERO_AR_DATE=1 make -j"$JOBS" install )

  install_name_tool -id @rpath/libtdjson.dylib "$install/lib/libtdjson.dylib"
  lipo -info "$install/lib/libtdjson.dylib"
}

build_slice ios      OS        arm64
build_slice ios-sim  SIMULATOR "$SIM_ARCHS"

echo "==> assembling libtdjson.xcframework"
rm -rf "$out_path/libtdjson.xcframework"
xcodebuild -create-xcframework \
  -library "$out_path/install-ios/lib/libtdjson.dylib" \
  -library "$out_path/install-ios-sim/lib/libtdjson.dylib" \
  -output "$out_path/libtdjson.xcframework"

# The XCFramework carries binaries only, so the headers ship beside it.
rm -rf "$out_path/include"
mkdir -p "$out_path/include"
rsync --recursive "$out_path/install-ios/include/" "$out_path/include/"
if [ ! -f "$out_path/include/td/telegram/td_json_client.h" ]; then
  echo "ERROR: td_json_client.h was not installed" >&2
  exit 1
fi

# Slim distribution folder. This is the only thing CI caches.
rm -rf "$dist_path/libtdjson.xcframework" "$dist_path/include"
cp -R "$out_path/libtdjson.xcframework" "$dist_path/"
cp -R "$out_path/include" "$dist_path/"

echo "==> done"
ls "$dist_path"
