package setu.platform.android

import android.Manifest
import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionManager
import android.net.wifi.WifiManager
import android.os.Build

/** Checks what this device offers the app right now. No I/O, no prompts, nothing is started. */
internal class CapabilityProbe(private val context: Context) {
    fun probe(): AndroidCapabilities =
        AndroidCapabilities(
            mediaProjection = hasMediaProjection(),
            accessibilityServiceDeclared = declaresAccessibilityService(),
            multicastLock = canTakeMulticastLock(),
            sdkInt = Build.VERSION.SDK_INT.toLong(),
        )

    /** The system offers MediaProjection; consent is still asked for every session (P3). */
    private fun hasMediaProjection(): Boolean =
        context.getSystemService(MediaProjectionManager::class.java) != null

    /**
     * Our own package declares an AccessibilityService (none before P4). Querying our own package
     * needs no package-visibility declaration.
     */
    private fun declaresAccessibilityService(): Boolean {
        val intent = Intent(AccessibilityService.SERVICE_INTERFACE).setPackage(context.packageName)
        val services =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.queryIntentServices(
                    intent,
                    PackageManager.ResolveInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.queryIntentServices(intent, 0)
            }
        return services.isNotEmpty()
    }

    /** Wi-Fi hardware, the WifiManager service and the (install-time) multicast permission. */
    private fun canTakeMulticastLock(): Boolean {
        if (!context.packageManager.hasSystemFeature(PackageManager.FEATURE_WIFI)) return false
        val granted =
            context.checkSelfPermission(Manifest.permission.CHANGE_WIFI_MULTICAST_STATE) ==
                PackageManager.PERMISSION_GRANTED
        return granted && context.getSystemService(WifiManager::class.java) != null
    }
}
