# Device tree — Realme C3 / Narzo 10A (RMX2020/RMX2027)

LineageOS **17.1** (Android 10) bring-up tree. Vanilla, no GApps baked
in. Requires Realme UI 1.0 firmware base (A.33+, developed against
A.59) — the prebuilt vendor partition stays on the phone; this tree
builds system only (dynamic partition group = `system`,
`vendor_overlay/29`, VNDK 29, shipping API 29).

## Origin / attribution
Adapted for Android 10 from Realme-G70-Series
`device_realme_RMX2020` branch `lineage-18.1-rmui1` (prebuilt RMUI1
vendor layout), itself derived from AOSP/LineageOS device trees.
Apache-2.0. Hardware values (partition sizes, kernel offsets,
brightness curves, power profile, init/fstab layout) come from that
tree and stock RMUI1 behaviour; code was re-authored/adapted for
17.1 with the changes below. Vendor blobs are NOT in this repo —
they come from the vendor tree in the build manifest and remain
proprietary to their owners.

## 17.1 backport changes vs the 18.1-rmui1 base
- Honest stock-consistent Q fingerprint/description; coral A11
  spoof removed. Model = Realme C3.
- Brightness: removed the 57-entry
  `config_autoBrightnessLcdBacklightValues` that conflicted with
  the 6-level lux / 7-entry nits arrays (low-brightness suspect).
- Pruned R+ / unwanted: gsi_keys, updatable_apex, fastbootd, NFC
  stack (no NFC hardware), GoogleCameraGo, EngineerMode,
  controls permission, odm audio copy, RCS packages, blur/iorap/
  HDR/WFD/GBoard props, RealmeParts/Dirac hooks.
- Fixed system_prop.mk missing-backslash syntax bug; density
  unified to 320 (BoardConfig + prop + AAPT xhdpi).
- Init: no early adbd, no airplane-mode toggle hack, single
  oppo_fingerprints_sh definition, 0666 nodes tightened to 0660,
  perf_profile/swap scripts dropped (swapon_all only).
- Fstab: r/s GSI avb_keys removed (q-gsi key only).
- AVB: flags 3 kept and documented; testkey recovery path removed
  (no AVB private key in this public repo — OTA release-keys
  signing, done locally, is the trust anchor).
- SELinux: permissive domains removed (gmscore_app, recovery,
  kpoc_charger), `allow domain debugfs_ion` narrowed, fingerprint
  file_contexts spelling fixed. Enforcing is the goal; first
  userdebug build collects AVCs.
- Fingerprint (ET512 Egis + Silead): system adapter proxies the
  vendor oppo HIDL service; constructor no longer exit(0)s when
  the vendor service is late — it retries lazily per call and
  returns SYS_EIO until the vendor service registers.
- IMS: phh ImsService.apk route (via vendor blobs) + ImsInit +
  mtk-ims RROs; allow_ims_off / phh.ims.caf props added.

## Not included / known gaps
- `prebuilt/` kernel/dtbo/dtb binaries: NOT included (binary blobs
  from the base tree). Kernel builds from source
  (sarthakroy2002 Q branch); DTBO is expected from the kernel
  build (`TARGET_NEEDS_DTBOIMAGE`) — verify on first build, else
  add a stock A.59 dtbo.img under prebuilt/ and set
  BOARD_PREBUILT_DTBOIMAGE.
- `audio/audio_policy_configuration.xml`: not included; the stock
  vendor audio policy is used. Add a Q-valid policy if audio
  routing breaks.
- extract-files.sh / setup-makefiles.sh / perf_profile.sh /
  swap_enable.sh: not copied. Blob extraction is handled by the
  vendor tree in the manifest; proprietary-files.txt here is the
  reference list (EngineerMode removed, hashes unpinned — re-pin
  against A.59).
- GoogleCameraGo.apk: dropped (vanilla).
- Play Integrity in-ROM spoof: NOT in this tree (later phase,
  frameworks change). First build is userdebug bring-up only.

## Public repo notice
This is a public repository. It contains no secrets, keys, or
personal data. Never commit signing keys, AVB private keys, or
credentials here.
