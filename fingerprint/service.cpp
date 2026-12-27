/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#define LOG_TAG "fingerprint@2.1-service.RMX2020"
#include <android-base/logging.h>
#include <hidl/HidlTransportSupport.h>
#include "BiometricsFingerprint.h"

using android::hardware::biometrics::fingerprint::V2_1::implementation::BiometricsFingerprint;

int main() {
    LOG(INFO) << "RMX2020 fingerprint adapter starting";
    auto service = new BiometricsFingerprint();
    android::hardware::configureRpcThreadpool(1, true);
    if (service->registerAsService() != android::OK) {
        LOG(ERROR) << "failed to register fingerprint adapter";
        return 1;
    }
    LOG(INFO) << "RMX2020 fingerprint adapter ready";
    android::hardware::joinRpcThreadpool();
    return 1;
}
