# SPDX-License-Identifier: Apache-2.0
LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),RMX2020)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
