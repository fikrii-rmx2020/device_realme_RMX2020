# SPDX-License-Identifier: Apache-2.0
LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_SRC_FILES := libshim_showlogo.cpp
LOCAL_MODULE := libshim_showlogo
LOCAL_SHARED_LIBRARIES := libgui libui libutils
# libshowlogo.so is a 32-bit blob (/system/lib), so the shim must be 32-bit too.
LOCAL_MULTILIB := 32
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)
