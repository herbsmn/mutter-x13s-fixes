#!/usr/bin/env bash
set -euo pipefail
[[ $EUID != 0 && $(dpkg --print-architecture) == arm64 ]] || exit 1
repo=$(cd "$(dirname "$0")/.." && pwd)
cd "${1:?Pass the directory containing the source archives and fix-primary.patch}"
dsc=mutter_50.1-0ubuntu2.6.dsc
echo "f8fb3759c5f1739b5df6e90013f7873dc22639060868cb3a6517e78870cb574c  $dsc" | sha256sum -c -
grep -q '^From e58c910f23fc40c4ba8b6040be1f022887612aad ' fix-primary.patch
out=$(mktemp -d "$PWD/x13s2-XXXXXXXX")
echo "Output directory: $out"
dpkg-source -x "$dsc" "$out/mutter-50.1"
p="$out/mutter-50.1/debian/patches"
cp fix-primary.patch "$p/ubuntu/fix-duplicate-primary.patch"
cp "$repo/patches/0001-native-inherit-existing-drm-plane-assignments.patch" "$p/ubuntu/x13s-inherit-planes.patch"
cd "$out/mutter-50.1"
printf '\nubuntu/fix-duplicate-primary.patch\nubuntu/x13s-inherit-planes.patch\n' >> debian/patches/series
DEBFULLNAME="Local Builder" DEBEMAIL=builder@localhost.invalid dch --newversion '50.1-0ubuntu2.6+x13s2' --distribution resolute 'Apply GNOME !5228 and inherit initial KMS plane assignments.'
dpkg-source --before-build .
dpkg-checkbuilddeps
DEB_BUILD_OPTIONS="parallel=8 nocheck" dpkg-buildpackage -b -us -uc
echo "Packages in $out"
