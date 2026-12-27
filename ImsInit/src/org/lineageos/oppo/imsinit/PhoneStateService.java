// SPDX-License-Identifier: Apache-2.0
package org.lineageos.oppo.imsinit;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.IBinder;
import android.telephony.PhoneStateListener;
import android.telephony.ServiceState;
import android.telephony.TelephonyManager;
import android.util.Log;
import com.android.ims.ImsManager;
/**
 * MTK IMS does not reliably register after reboot under enforcing;
 * toggling Enhanced 4G off/on once data is in service forces a
 * fresh IMS request. Skipped on first boot.
 */
public class PhoneStateService extends Service {
    private ServiceState mLast;
    private void onState(ServiceState s) {
        boolean inService = s != null &&
            s.getDataRegState() == ServiceState.STATE_IN_SERVICE;
        boolean wasInService = mLast != null &&
            mLast.getDataRegState() == ServiceState.STATE_IN_SERVICE;
        mLast = s;
        if (!inService || wasInService) return;
        SharedPreferences prefs = getSharedPreferences("prefs", MODE_PRIVATE);
        if (prefs.getBoolean("first_time", true)) {
            prefs.edit().putBoolean("first_time", false).apply();
            Log.i("ImsInit", "first boot, skipping IMS toggle");
            return;
        }
        if (ImsManager.isEnhanced4gLteModeSettingEnabledByUser(this)) {
            Log.i("ImsInit", "toggling Enhanced 4G to re-request IMS");
            ImsManager.setEnhanced4gLteModeSetting(this, false);
            new Thread(() -> {
                try { Thread.sleep(1000); } catch (InterruptedException ignored) {}
                ImsManager.setEnhanced4gLteModeSetting(this, true);
            }).start();
        }
    }
    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        TelephonyManager tm = getSystemService(TelephonyManager.class);
        if (tm != null) {
            onState(tm.getServiceState());
            tm.listen(new PhoneStateListener() {
                @Override public void onServiceStateChanged(ServiceState s) { onState(s); }
            }, PhoneStateListener.LISTEN_SERVICE_STATE);
        }
        return START_STICKY;
    }
    @Override public IBinder onBind(Intent intent) { return null; }
}
