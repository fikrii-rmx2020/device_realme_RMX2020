// SPDX-License-Identifier: Apache-2.0
package org.lineageos.oppo.imsinit;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
/** Starts the IMS re-request service after boot. */
public class BootCompletedReceiver extends BroadcastReceiver {
    @Override public void onReceive(Context context, Intent intent) {
        Log.i("ImsInit", "boot completed, starting PhoneStateService");
        context.startService(new Intent(context, PhoneStateService.class));
    }
}
