# Hardware observations

| Build | Observation |
| --- | --- |
| Before inheritance | One affected boot recorded 20 direct CRTC switching failures for plane 48. |
| 50.1-0ubuntu2.6+x13s2 | On two consecutive boots, both Shell processes logged primary plane 48 on CRTC 91 and plane 54 on CRTC 92. The journal checks found zero atomic commit errors and no frame scheduling warnings. Both displays were active and DP-2 was primary in the desktop session. |

The baseline counted DRM debug messages. The follow-up counted logged commit errors. These are different measurements. Object IDs can change across boots.

## Repeat the check

1. Connect the external display before boot. Record whether the kernel detects it, which screen shows the greeter, and whether the desktop responds after login.
2. Check both connectors and plane inheritance, then compare against a boot without the external display.

```bash
grep -H . /sys/class/drm/card*-*/status
sudo journalctl -b _COMM=gnome-shell --no-pager | grep -Ei 'X13S-KMS|drmModeAtomicCommit|Page flip failed'
sudo journalctl -k -b --no-pager | grep -Ei 'switching CRTC directly|atomic core check failed'
```

The kernel messages may require DRM atomic debugging. An empty grep alone does not establish a successful test.

3. Test hotplug, suspend with both displays, and unplug during suspend separately. Check that reconnecting restores the expected layout.

## Limits

A later suspend test still logged a cursor update failure with `Invalid argument`. The startup tests do not establish a fix for that warning, cursor inheritance on other devices, DRM leases, or other GPU drivers. The disk unlock prompt runs before Mutter. A disconnected DRM connector at that stage needs separate investigation.
