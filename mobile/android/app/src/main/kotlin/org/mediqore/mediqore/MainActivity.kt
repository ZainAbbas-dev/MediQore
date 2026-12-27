package org.mediqore.mediqore

import android.animation.ValueAnimator
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var emergency: EmergencyChannel? = null

    // M5 FE-2, FE-4: emergency SMS, alarm and coverage.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        emergency = EmergencyChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        emergency?.dispose()
        emergency = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android invokes this when the first app frame is ready.
            splashScreen.setOnExitAnimationListener { splashView ->
                if (ValueAnimator.areAnimatorsEnabled()) {
                    splashView.animate()
                        .alpha(0f)
                        .setDuration(200L)
                        .withEndAction { splashView.remove() }
                        .start()
                } else {
                    splashView.remove()
                }
            }
        }
    }
}
