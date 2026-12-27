# SPDX-License-Identifier: Apache-2.0
# System properties, RMX2020 17.1. Pruned of R+/debug/vendor-app props.
PRODUCT_PRODUCT_PROPERTIES += ro.sf.lcd_density=320

# IMS / VoLTE overrides (phh ImsService route)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.dbg.allow_ims_off=1 \
    persist.dbg.volte_avail_ovr=1 \
    persist.dbg.vt_avail_ovr=1 \
    persist.dbg.wfc_avail_ovr=1 \
    persist.sys.phh.ims.caf=true

# Dex2oat (8 cores)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    dalvik.vm.dex2oat64.enabled=true \
    dalvik.vm.image-dex2oat-filter=quicken \
    dalvik.vm.image-dex2oat-threads=8 \
    dalvik.vm.dex2oat-filter=quicken \
    dalvik.vm.dex2oat-threads=8 \
    dalvik.vm.boot-dex2oat-threads=8

# LMKD (Q-era psi props; verify on first boot)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.lmk.psi_complete_stall_ms=150 \
    ro.lmk.swap_free_low_percentage=20

# Privapp permissions: log during bring-up, enforce for release
# once permission lists are proven complete.
PRODUCT_PRODUCT_PROPERTIES += ro.control_privapp_permissions=log

# ZRAM writeback timing
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.zram.mark_idle_delay_mins=60 \
    ro.zram.first_wb_delay_mins=180 \
    ro.zram.periodic_wb_delay_hours=24

# First API level (true value; legacy integrity evaluation)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += ro.product.first_api_level=29
