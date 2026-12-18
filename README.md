# Mutter on the ThinkPad X13s

Experimental fix for a display freeze during the handoff to GNOME on the Lenovo ThinkPad X13s (Qualcomm SC8280XP). Tested on Ubuntu 26.04 arm64, GNOME Wayland, with an HP LA2405x attached over USB-C DisplayPort.

## What went wrong

With both displays active at startup, the kernel had primary plane 48 on CRTC 91. GNOME Shell at the login screen tried to assign it directly to CRTC 92. DRM rejected the request with `-EINVAL` and logged `switching CRTC directly`. A later commit detached the plane, after which it could be assigned to CRTC 92.

Mutter's native KMS allocator can reuse planes it knows are assigned. The [patch](patches/0001-native-inherit-existing-drm-plane-assignments.patch) records each plane's CRTC ID at enumeration and seeds the first usable primary and cursor assignments for each non-leased CRTC. Later configuration changes continue to use the existing allocator. The snapshot is only for startup. The patch includes diagnostic messages prefixed with `X13S-KMS`.

The test build also includes the [GNOME primary-monitor reporting fix (!5228)](https://gitlab.gnome.org/GNOME/mutter/-/merge_requests/5228), already present in the previous local build. The build script takes that upstream patch separately. Only the plane inheritance change is maintained here.

## Reproduce the Ubuntu build

Use an Ubuntu 26.04 arm64 build environment with source repositories enabled and the matching source version available. Run from this repository. If the version has left the archive, use a trusted copy of the matching signed source descriptor and accompanying archives in the build directory.

```bash
sudo apt-get install build-essential devscripts dpkg-dev
sudo apt-get build-dep mutter
mkdir -p ../mutter-build
(cd ../mutter-build && apt-get source --download-only mutter=50.1-0ubuntu2.6)
curl -fL https://gitlab.gnome.org/GNOME/mutter/-/commit/e58c910f23fc40c4ba8b6040be1f022887612aad.patch -o ../mutter-build/fix-primary.patch
bash scripts/build-ubuntu.sh ../mutter-build
```

Review the upstream patch before building. The script verifies the source descriptor hash and checks the upstream patch's commit header. It produces `50.1-0ubuntu2.6+x13s2` and skips the test suite, matching the local hardware experiment. It does not install packages.

## Optional local installation

Save your work and keep a way to restore the distribution packages from a text console. These packages affect both the greeter and your desktop. From the build output directory printed by the script, use Bash to preview the transaction.

```bash
v=50.1-0ubuntu2.6+x13s2
packages=(./mutter-common_${v}_all.deb ./{mutter-common-bin,libmutter-18-0,gir1.2-mutter-18}_${v}_arm64.deb)
sudo apt-get -s --no-remove install "${packages[@]}"
```

If the preview shows the expected four packages and no removals, run `sudo apt-get --no-remove install "${packages[@]}"` in the same shell, then reboot. To revert, select matching distribution versions of all four packages using `apt-cache policy` and preview the downgrade first.

See [hardware results and limitations](TESTING.md). The [X13s kernel patches](https://github.com/herbsmn/linux_ms_dev_kit/tree/x13s-combined-dpu) address separate issues including USB-C detection during boot and display timeouts after unplugging during suspend.
