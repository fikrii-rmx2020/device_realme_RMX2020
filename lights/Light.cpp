/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
#define LOG_TAG "LightsService.RMX2020"
#include "Light.h"
#include <android-base/logging.h>
#include <fstream>
namespace android::hardware::light::V2_0::implementation {
namespace {
constexpr const char* kBrightness = "/sys/class/leds/lcd-backlight/brightness";
constexpr const char* kMaxBrightness = "/sys/class/leds/lcd-backlight/max_brightness";
int readInt(const char* path, int def) {
    std::ifstream f(path); int v; f >> v; return f.fail() ? def : v;
}
int rgbToBrightness(const LightState& s) {
    int c = s.color & 0x00ffffff;
    return ((77 * ((c >> 16) & 0xff)) + (150 * ((c >> 8) & 0xff)) +
            (29 * (c & 0xff))) >> 8;
}
}  // namespace
Return<Status> Light::setLight(Type type, const LightState& state) {
    if (type != Type::BACKLIGHT) return Status::LIGHT_NOT_SUPPORTED;
    std::lock_guard<std::mutex> lock(mLock);
    int max = readInt(kMaxBrightness, 255);
    if (max <= 0) max = 255;
    int value = rgbToBrightness(state) * max / 255;
    std::ofstream f(kBrightness);
    f << value;
    if (f.fail()) LOG(WARNING) << "failed writing backlight " << value;
    return Status::SUCCESS;
}
Return<void> Light::getSupportedTypes(getSupportedTypes_cb cb) {
    cb(std::vector<Type>{Type::BACKLIGHT});
    return Void();
}
}  // namespace android::hardware::light::V2_0::implementation
