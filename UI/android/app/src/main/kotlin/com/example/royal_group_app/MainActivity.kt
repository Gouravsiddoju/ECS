package com.example.royal_group_app

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Enable high refresh rate for smoother animations
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            window.attributes.layoutInDisplayCutoutMode = 
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        
        // Request highest refresh rate available on the device
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.attributes.preferredDisplayModeId = getHighestRefreshRateMode()
        }
    }
    
    private fun getHighestRefreshRateMode(): Int {
        val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        }
        
        val modes = display?.supportedModes ?: return 0
        var highestMode = modes[0]
        
        for (mode in modes) {
            if (mode.refreshRate > highestMode.refreshRate) {
                highestMode = mode
            }
        }
        
        return highestMode.modeId
    }
}
