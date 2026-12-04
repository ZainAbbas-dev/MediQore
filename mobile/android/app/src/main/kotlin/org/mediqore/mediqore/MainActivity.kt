package org.mediqore.mediqore

import android.animation.ValueAnimator
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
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
