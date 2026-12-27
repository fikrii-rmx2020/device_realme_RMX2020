/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#pragma once
#include <android/hardware/light/2.0/ILight.h>
#include <mutex>
namespace android::hardware::light::V2_0::implementation {
class Light : public ILight {
  public:
    Return<Status> setLight(Type type, const LightState& state) override;
    Return<void> getSupportedTypes(getSupportedTypes_cb cb) override;
  private:
    std::mutex mLock;
};
}  // namespace android::hardware::light::V2_0::implementation
