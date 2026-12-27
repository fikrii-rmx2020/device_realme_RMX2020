# SPDX-License-Identifier: Apache-2.0
# Q (LOS 17.1) Soong has no runtime_resource_overlay module type;
# use the Make RRO package rule instead (defaults to product/overlay).
LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_MODULE_TAGS := optional
LOCAL_PACKAGE_NAME := TetheringConfigOverlay
LOCAL_SDK_VERSION := current
LOCAL_CERTIFICATE := platform
LOCAL_RRO_THEME := TetheringConfigOverlay
include $(BUILD_RRO_PACKAGE)
