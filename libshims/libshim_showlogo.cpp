/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
// Symbol shims for KPOC libshowlogo (built against older libgui).
#include <gui/SurfaceComposerClient.h>
namespace android {
extern "C" void _ZN7android21SurfaceComposerClient11Transaction20setDisplayProjectionERKNS_2spINS_7IBinderEEEjRKNS_4RectES9_(
        const sp<IBinder>& token, uint32_t orientation,
        const Rect& layerStackRect, const Rect& displayRect) {
    SurfaceComposerClient::Transaction t;
    t.setDisplayProjection(token, static_cast<ui::Rotation>(orientation),
                           layerStackRect, displayRect);
    t.apply();
}
extern "C" void _ZN7android14SurfaceControl7releaseEv() {}
}  // namespace android
