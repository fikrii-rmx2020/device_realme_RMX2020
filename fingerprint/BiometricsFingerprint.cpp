/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#define LOG_TAG "fingerprint@2.1-service.RMX2020"
#include "BiometricsFingerprint.h"
#include <log/log.h>
#include <vector>

namespace android::hardware::biometrics::fingerprint::V2_1::implementation {
namespace {
bool gReceivedCancel = false;
bool gReceivedEnumerate = false;
uint64_t gDeviceId = 0;
std::vector<uint32_t> gKnownFingers;
}  // namespace

class OppoClientCallback : public oppo::IBiometricsFingerprintClientCallback {
  public:
    explicit OppoClientCallback(sp<AospCallback> cb) : mCb(std::move(cb)) {}
    sp<AospCallback> mCb;
    Return<void> onEnrollResult(uint64_t d, uint32_t f, uint32_t g, uint32_t r) override {
        if (mCb) mCb->onEnrollResult(d, f, g, r);
        return Void();
    }
    Return<void> onAcquired(uint64_t d, oppo::FingerprintAcquiredInfo i, int32_t v) override {
        if (mCb) mCb->onAcquired(d, static_cast<FingerprintAcquiredInfo>(i), v);
        return Void();
    }
    Return<void> onAuthenticated(uint64_t d, uint32_t f, uint32_t g,
                                 const hidl_vec<uint8_t>& t) override {
        if (mCb) mCb->onAuthenticated(d, f, g, t);
        return Void();
    }
    Return<void> onError(uint64_t d, oppo::FingerprintError e, int32_t v) override {
        if (e == oppo::FingerprintError::ERROR_CANCELED) gReceivedCancel = true;
        if (mCb) mCb->onError(d, static_cast<FingerprintError>(e), v);
        return Void();
    }
    Return<void> onRemoved(uint64_t d, uint32_t f, uint32_t g, uint32_t r) override {
        if (mCb) mCb->onRemoved(d, f, g, r);
        return Void();
    }
    Return<void> onEnumerate(uint64_t d, uint32_t f, uint32_t g, uint32_t r) override {
        gReceivedEnumerate = true;
        if (mCb) mCb->onEnumerate(d, f, g, r);
        return Void();
    }
    Return<void> onTouchUp(uint64_t) override { return Void(); }
    Return<void> onTouchDown(uint64_t) override { return Void(); }
    Return<void> onSyncTemplates(uint64_t d, const hidl_vec<uint32_t>& f,
                                 uint32_t) override {
        gDeviceId = d;
        gKnownFingers.assign(f.begin(), f.end());
        return Void();
    }
    Return<void> onFingerprintCmd(int32_t, const hidl_vec<uint32_t>&, uint32_t) override { return Void(); }
    Return<void> onImageInfoAcquired(uint32_t, uint32_t, uint32_t) override { return Void(); }
    Return<void> onMonitorEventTriggered(uint32_t, const hidl_string&) override { return Void(); }
    Return<void> onEngineeringInfoUpdated(uint32_t, const hidl_vec<uint32_t>&,
                                          const hidl_vec<hidl_string>&) override { return Void(); }
};

BiometricsFingerprint::BiometricsFingerprint() = default;
BiometricsFingerprint::~BiometricsFingerprint() = default;

sp<oppo::IBiometricsFingerprint> BiometricsFingerprint::vendor() {
    std::lock_guard<std::mutex> lock(mLock);
    if (mVendor == nullptr) {
        mVendor = oppo::IBiometricsFingerprint::tryGetService();
        if (mVendor == nullptr) {
            ALOGW("vendor oppo fingerprint service not registered yet");
        }
    }
    return mVendor;
}

RequestStatus BiometricsFingerprint::map(oppo::RequestStatus s) {
    // Vendor enum values mirror AOSP RequestStatus by design.
    return static_cast<RequestStatus>(s);
}

Return<uint64_t> BiometricsFingerprint::setNotify(const sp<AospCallback>& cb) {
    mClient = cb;
    auto v = vendor();
    if (v == nullptr) return 0;
    mCallback = new OppoClientCallback(cb);
    mDeviceId = v->setNotify(mCallback);
    if (mDeviceId != 0) gDeviceId = mDeviceId;
    return mDeviceId;
}
Return<uint64_t> BiometricsFingerprint::preEnroll() {
    auto v = vendor(); return v ? uint64_t(v->preEnroll()) : 0;
}
Return<RequestStatus> BiometricsFingerprint::enroll(
        const hidl_array<uint8_t, 69>& hat, uint32_t gid, uint32_t t) {
    auto v = vendor();
    return v ? map(v->enroll(hat, gid, t)) : RequestStatus::SYS_EIO;
}
Return<RequestStatus> BiometricsFingerprint::postEnroll() {
    auto v = vendor(); return v ? map(v->postEnroll()) : RequestStatus::SYS_EIO;
}
Return<uint64_t> BiometricsFingerprint::getAuthenticatorId() {
    auto v = vendor(); return v ? uint64_t(v->getAuthenticatorId()) : 0;
}
Return<RequestStatus> BiometricsFingerprint::cancel() {
    auto v = vendor();
    if (!v) return RequestStatus::SYS_EIO;
    gReceivedCancel = false;
    auto ret = map(v->cancel());
    if (!gReceivedCancel && mClient != nullptr) {
        mClient->onError(gDeviceId, FingerprintError::ERROR_CANCELED, 0);
    }
    return ret;
}
Return<RequestStatus> BiometricsFingerprint::enumerate() {
    auto v = vendor();
    if (!v) return RequestStatus::SYS_EIO;
    gReceivedEnumerate = false;
    auto ret = map(v->enumerate());
    if (ret == RequestStatus::SYS_OK && !gReceivedEnumerate && mClient != nullptr) {
        if (gKnownFingers.empty()) {
            mClient->onEnumerate(gDeviceId, 0, 0, 0);
        } else {
            size_t remaining = gKnownFingers.size();
            for (uint32_t fid : gKnownFingers) {
                mClient->onEnumerate(gDeviceId, fid, 0, --remaining);
            }
        }
    }
    return ret;
}
Return<RequestStatus> BiometricsFingerprint::remove(uint32_t gid, uint32_t fid) {
    auto v = vendor(); return v ? map(v->remove(gid, fid)) : RequestStatus::SYS_EIO;
}
Return<RequestStatus> BiometricsFingerprint::setActiveGroup(
        uint32_t gid, const hidl_string& path) {
    auto v = vendor();
    return v ? map(v->setActiveGroup(gid, path)) : RequestStatus::SYS_EIO;
}
Return<RequestStatus> BiometricsFingerprint::authenticate(uint64_t op, uint32_t gid) {
    auto v = vendor();
    return v ? map(v->authenticate(op, gid)) : RequestStatus::SYS_EIO;
}
}  // namespace android::hardware::biometrics::fingerprint::V2_1::implementation
