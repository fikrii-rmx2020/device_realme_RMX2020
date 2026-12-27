# SPDX-License-Identifier: Apache-2.0
# Device makefile, RMX2020 LineageOS 17.1 (vanilla, prebuilt vendor).
DEVICE_PATH := device/realme/RMX2020

# Proprietary blobs (system-side; vendor partition stays stock)
$(call inherit-product, vendor/realme/RMX2020/RMX2020-vendor.mk)

PRODUCT_SHIPPING_API_LEVEL := 29
# VNDK 29 is the platform version on 17.1; no EXTRA_VNDK (that was for 18.1)
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false
PRODUCT_COMPATIBLE_PROPERTY_OVERRIDE := true

TARGET_SCREEN_HEIGHT := 1560
TARGET_SCREEN_WIDTH := 720

# Audio (stock vendor policy used; no device audio policy copy)
PRODUCT_PACKAGES += audio.a2dp.default

# Ramdisk fstab
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/rootdir/etc/fstab.mt6768:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6768

# Fingerprint adapter (ET512 Egis + Silead via vendor oppo HAL)
PRODUCT_PACKAGES += android.hardware.biometrics.fingerprint@2.1-service.RMX2020
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.fingerprint.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/handheld_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.telephony.ims.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.telephony.ims.xml

# HIDL base libs (needed on Q)
PRODUCT_PACKAGES += libhidltransport libhwbinder

# IMS / VoLTE (phh ImsService.apk via vendor blobs + ImsInit + RROs)
PRODUCT_PACKAGES += mtk-ims mtk-ims-telephony ImsInit

# Init
PRODUCT_PACKAGES += init.mt6768.rc fstab.mt6768

# Keylayouts / IDC
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/idc/mtk-kpd.idc:$(TARGET_COPY_OUT_SYSTEM)/usr/idc/mtk-kpd.idc \
    $(DEVICE_PATH)/keylayout/mtk-kpd.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/mtk-kpd.kl \
    $(DEVICE_PATH)/keylayout/touchpanel.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/touchpanel.kl

# KPOC (off-mode charging) support libs
PRODUCT_PACKAGES += libsuspend android.hardware.health@2.0

# Lights
PRODUCT_PACKAGES += android.hardware.light@2.0-service.RMX2020

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(DEVICE_PATH)/overlay
PRODUCT_PACKAGES += NotchBarKiller TetheringConfigOverlay WifiOverlay

# Privapp permissions (IMS only; EngineerMode removed)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/permissions/privapp-permissions-mediatek.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-mediatek.xml

# Properties
-include $(DEVICE_PATH)/system_prop.mk

# Recovery init
PRODUCT_PACKAGES += init.recovery.mt6768.rc

# Density (320dpi = xhdpi)
PRODUCT_AAPT_CONFIG := xhdpi
PRODUCT_AAPT_PREF_CONFIG := xhdpi
PRODUCT_AAPT_PREBUILT_DPI := xhdpi hdpi

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)
PRODUCT_PACKAGES += libshim_showlogo

# Vendor overlay (soundtrigger disable fragment etc.)
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/vendor-overlay/,$(TARGET_COPY_OUT_PRODUCT)/vendor_overlay/29)

PRODUCT_PACKAGES += wpa_supplicant.conf
