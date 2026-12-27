/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#pragma once
#include <android/hardware/biometrics/fingerprint/2.1/IBiometricsFingerprint.h>
#include <vendor/oppo/hardware/biometrics/fingerprint/2.1/IBiometricsFingerprint.h>
#include <mutex>

namespace android::hardware::biometrics::fingerprint::V2_1::implementation {

using AospCallback = IBiometricsFingerprintClientCallback;
namespace oppo = vendor::oppo::hardware::biometrics::fingerprint::V2_1;

class OppoClientCallback;

// Adapter: exposes AOSP fingerprint 2.1, proxies the vendor oppo
// service which dispatches Egis ET512 / Silead underneath.
// The vendor service may register late; we never exit on missing
// vendor service, we retry lazily and report SYS_EIO meanwhile.
struct BiometricsFingerprint : public IBiometricsFingerprint {
    BiometricsFingerprint();
    ~BiometricsFingerprint();
    Return<uint64_t> setNotify(const sp<AospCallback>& cb) override;
    Return<uint64_t> preEnroll() override;
    Return<RequestStatus> enroll(const hidl_array<uint8_t, 69>& hat,
                                 uint32_t gid, uint32_t timeoutSec) override;
    Return<RequestStatus> postEnroll() override;
    Return<uint64_t> getAuthenticatorId() override;
    Return<RequestStatus> cancel() override;
    Return<RequestStatus> enumerate() override;
    Return<RequestStatus> remove(uint32_t gid, uint32_t fid) override;
    Return<RequestStatus> setActiveGroup(uint32_t gid,
                                         const hidl_string& path) override;
    Return<RequestStatus> authenticate(uint64_t opId, uint32_t gid) override;

  private:
    sp<oppo::IBiometricsFingerprint> vendor();  // nullptr if absent
    static RequestStatus map(oppo::RequestStatus s);
    std::mutex mLock;
    sp<oppo::IBiometricsFingerprint> mVendor;
    sp<OppoClientCallback> mCallback;
    sp<AospCallback> mClient;
    uint64_t mDeviceId = 0;
};

}  // namespace android::hardware::biometrics::fingerprint::V2_1::implementation
