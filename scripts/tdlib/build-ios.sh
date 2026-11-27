#!/bin/sh
# ITz - iOS-only TDLib XCFramework.
# iOS device arm64 plus iOS simulator arm64 and x86_64.
# Trimmed from tdlib/td example/ios/build.sh at
# e7ac61dd69409c31b3c8c7367b33b07eecce701f.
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
  staged="$out_path/libs/$slice"
  openssl="$OPENSSL_ROOT/$slice"

  if [ ! -f "$openssl/lib/libcrypto.a" ]; then
    echo "ERROR: missing $openssl/lib/libcrypto.a - run build-openssl-ios.sh first" >&2
    exit 1
  fi

  rm -rf "$build" "$install" "$staged"
  mkdir -p "$build" "$install" "$staged"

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

  # CMake installs libtdjson.1.8.71.dylib plus an unversioned symlink
  # libtdjson.dylib. xcodebuild copies a symlink verbatim, leaving a dangling
  # link inside the XCFramework, so dereference it into a staging directory
  # before packaging. This was the cause of the empty framework.
  if [ ! -e "$install/lib/libtdjson.dylib" ]; then
    echo "ERROR: $install/lib/libtdjson.dylib was not installed" >&2
    ls -la "$install/lib" >&2
    exit 1
  fi
  cp -L "$install/lib/libtdjson.dylib" "$staged/libtdjson.dylib"

  if [ -L "$staged/libtdjson.dylib" ] || [ ! -f "$staged/libtdjson.dylib" ]; then
    echo "ERROR: $staged/libtdjson.dylib is not a real file" >&2
    exit 1
  fi

  install_name_tool -id @rpath/libtdjson.dylib "$staged/libtdjson.dylib"
  echo "--- $slice staged library:"
  lipo -info "$staged/libtdjson.dylib"
  ls -l "$staged/libtdjson.dylib"
}

build_slice ios      OS        arm64
build_slice ios-sim  SIMULATOR "$SIM_ARCHS"

echo "==> assembling libtdjson.xcframework"
rm -rf "$out_path/libtdjson.xcframework"
xcodebuild -create-xcframework \
  -library "$out_path/libs/ios/libtdjson.dylib" \
  -library "$out_path/libs/ios-sim/libtdjson.dylib" \
  -output "$out_path/libtdjson.xcframework"

# Fail here, not in the app job, if a slice did not survive packaging.
for slice in ios-arm64 ios-arm64_x86_64-simulator; do
  slice_lib="$out_path/libtdjson.xcframework/$slice/libtdjson.dylib"
  if [ ! -f "$slice_lib" ]; then
    echo "ERROR: XCFramework is missing $slice/libtdjson.dylib" >&2
    find "$out_path/libtdjson.xcframework" -maxdepth 3 >&2
    exit 1
  fi
  echo "--- $slice:"
  lipo -info "$slice_lib"
done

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
du -sh "$dist_path"
ls "$dist_path"
