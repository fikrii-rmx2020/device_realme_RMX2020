# SPDX-License-Identifier: Apache-2.0
# BoardConfig for RMX2020, LineageOS 17.1, prebuilt RMUI1 vendor.
DEVICE_PATH := device/realme/RMX2020

TARGET_OTA_ASSERT_DEVICE := RMX2020,RMX2027,rmx2020

# Architecture (Helio G70: 2x Cortex-A75 + 6x Cortex-A55)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a75
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a75

TARGET_BOARD_PLATFORM := mt6768
TARGET_BOOTLOADER_BOARD_NAME := oppo6768
TARGET_NO_BOOTLOADER := true

# Kernel (source build; Q branch via manifest)
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_TAGS_OFFSET := 0x0bc08000
BOARD_RAMDISK_OFFSET := 0x07c08000
BOARD_KERNEL_SECOND_OFFSET := 0x00e88000
BOARD_DTB_OFFSET := 0x0bc08000
BOARD_BOOT_HEADER_VERSION := 2
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_KERNEL_SOURCE := kernel/realme/RMX2020
TARGET_KERNEL_CONFIG := RMX2020_defconfig
TARGET_KERNEL_CLANG_COMPILE := true
# No clang version pin: use the 17.1 tree's default prebuilt clang.
# The 18.1 tree pinned r353983c1, which 17.1 may not ship. If the
# Q kernel branch needs a specific clang, pin it here after checking.
BOARD_KERNEL_IMAGE_NAME := Image.gz
# DTBO expected from kernel build. If the Q kernel does not emit
# dtbo.img, add stock A.59 dtbo.img to prebuilt/ and set
# BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
TARGET_NEEDS_DTBOIMAGE := true
BOARD_MKBOOTIMG_ARGS += --base $(BOARD_KERNEL_BASE)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --second_offset $(BOARD_KERNEL_SECOND_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

# AVB: flags 3 (verity + verification disabled) is required while
# vendor/vbmeta_vendor stay stock and the bootloader is unlocked.
# No testkey paths, and no AVB private key in this public repo.
# OTA trust anchor = locally-held release-keys signing.
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# Metadata / partitions
BOARD_USES_METADATA_PARTITION := true
BOARD_ROOT_EXTRA_FOLDERS += metadata
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_CACHEIMAGE_PARTITION_SIZE := 452984832
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_USERDATAIMAGE_PARTITION_SIZE := 118388391936
# 2 GiB headroom in system (NikGapps Core space).
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 2147483648
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := system/product
TARGET_FS_CONFIG_GEN := $(DEVICE_PATH)/config.fs

# Dynamic partitions: system only (vendor stays prebuilt on device)
BOARD_SUPER_PARTITION_SIZE := 6685720576
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 6681526272
BOARD_MAIN_PARTITION_LIST := system
BOARD_SUPER_PARTITION_ERROR_LIMIT := 6979321856

# Recovery (PBRP is the user's recovery; tree recovery is fallback)
BOARD_USES_RECOVERY_AS_BOOT := false
TARGET_NO_RECOVERY := false
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.mt6768
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_RELEASETOOLS_EXTENSIONS := $(DEVICE_PATH)

# SELinux: prebuilt vendor policy (v29) + plat-private additions.
# Enforcing goal: no permissive domains, no IGNORE_NEVERALLOWS.
TARGET_USES_PREBUILT_VENDOR_SEPOLICY := true
BOARD_PLAT_PRIVATE_SEPOLICY_DIR := $(DEVICE_PATH)/sepolicy/private

# Shim for KPOC libshowlogo
TARGET_LD_SHIM_LIBS := /system/lib/libshowlogo.so|libshim_showlogo.so

# Display density: 720x1560 panel, stock ~320dpi class.
TARGET_SCREEN_DENSITY := 320

# Audio: Q requires XML audio policy (stock vendor policy is XML);
# flag was dropped as default in R+ tree this was backported from.
USE_XML_AUDIO_POLICY_CONF := 1
