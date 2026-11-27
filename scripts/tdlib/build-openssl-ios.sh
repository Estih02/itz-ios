#!/bin/sh
# ITz - OpenSSL for iOS device and iOS simulator only.
# Derived from tdlib/td example/ios/build-openssl.sh at
# e7ac61dd69409c31b3c8c7367b33b07eecce701f. Upstream logic is unchanged;
# only the platform list is trimmed.
set -eu

OPENSSL_ROOT="${OPENSSL_ROOT:-$(pwd)/third_party/openssl}"
WORK="${WORK:-$(pwd)/third_party/Python-Apple-support}"
PATCH="${PATCH:?set PATCH to <TDLib>/example/ios/Python-Apple-support.patch}"
PIN=6f43aba0ddd5a9f52f39775d0141bd4363614020

if [ ! -d "$WORK" ]; then
  git clone https://github.com/beeware/Python-Apple-support "$WORK"
fi

(
  cd "$WORK"
  git fetch --all --quiet
  git checkout --quiet "$PIN"
  git reset --hard --quiet
  git apply "$PATCH"
)

for target in iOS iOS-simulator; do
  if [ "$target" = "iOS" ]; then slice=ios; else slice=ios-sim; fi

  echo "==> OpenSSL $target"
  ( cd "$WORK" && SOURCE_DATE_EPOCH=1 ZERO_AR_DATE=1 make "OpenSSL-$target" )

  rm -rf "$OPENSSL_ROOT/$slice"
  mkdir -p "$OPENSSL_ROOT/$slice/lib"
  cp "$WORK/merge/$target/openssl/lib/libcrypto.a" "$OPENSSL_ROOT/$slice/lib/"
  cp "$WORK/merge/$target/openssl/lib/libssl.a"    "$OPENSSL_ROOT/$slice/lib/"
  cp -R "$WORK/merge/$target/openssl/include"      "$OPENSSL_ROOT/$slice/include"

  echo "--- $slice libcrypto:"
  lipo -info "$OPENSSL_ROOT/$slice/lib/libcrypto.a"
done

# The simulator TDLib slice is built for arm64 and x86_64, so its OpenSSL
# archives must contain both, or the TDLib link fails late and confusingly.
sim="$OPENSSL_ROOT/ios-sim/lib/libcrypto.a"
for arch in arm64 x86_64; do
  if ! lipo -info "$sim" | grep -q "$arch"; then
    echo "ERROR: $sim does not contain $arch" >&2
    lipo -info "$sim" >&2
    exit 1
  fi
done

echo "==> OpenSSL for iOS is ready"
