/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#define LOG_TAG "light@2.0-service.RMX2020"
#include <android-base/logging.h>
#include <hidl/HidlTransportSupport.h>
#include "Light.h"
using android::hardware::light::V2_0::implementation::Light;
int main() {
    auto service = new Light();
    android::hardware::configureRpcThreadpool(1, true);
    if (service->registerAsService() != android::OK) {
        LOG(ERROR) << "failed to register light HAL";
        return 1;
    }
    android::hardware::joinRpcThreadpool();
    return 1;
}
