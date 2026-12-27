# SPDX-License-Identifier: Apache-2.0
# LineageOS 17.1 product makefile for Realme C3 (RMX2020).
# Vanilla: no GApps. User may flash NikGapps Core (arm64, A10)
# separately before first boot.

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, device/realme/RMX2020/device.mk)
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_RMX2020
PRODUCT_DEVICE := RMX2020
PRODUCT_BRAND := realme
PRODUCT_MODEL := Realme C3
PRODUCT_MANUFACTURER := realme

TARGET_BOOT_ANIMATION_RES := 720
PRODUCT_GMS_CLIENTID_BASE := android-oppo

# Honest stock-consistent Android 10 identity (no foreign spoof).
# TODO(verify): confirm incremental against A.59
# ro.build.version.incremental / ro.build.display.id on device.
BUILD_FINGERPRINT := "realme/RMX2020/RMX2020:10/QP1A.190711.020/RMX2020_11.A.59:user/release-keys"
PRODUCT_BUILD_PROP_OVERRIDES += \
    TARGET_DEVICE=RMX2020 \
    PRODUCT_NAME=RMX2020 \
    PRIVATE_BUILD_DESC="full_oppo6769-user 10 QP1A.190711.020 RMX2020_11.A.59 release-keys"
