package com.johnvega.therapylab

import android.app.Activity
import android.os.Bundle
import android.widget.TextView

/**
 * One screen, no external libraries: it shows which build is installed
 * (so a tester can match a bug report to a pipeline run) and a few
 * examples of the validation rule.
 */
class MainActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val examples = listOf(4 to 5, 4 to 8, 9 to 11)
        val lines = examples.joinToString("\n") { (current, requested) ->
            val result = StimulationLevelValidator.validate(current, requested)
            "$current -> $requested: $result"
        }

        val view = TextView(this)
        view.textSize = 18f
        view.setPadding(48, 96, 48, 48)
        view.text = buildString {
            appendLine("Therapy Lab")
            appendLine("Version ${BuildConfig.VERSION_NAME} (build ${BuildConfig.VERSION_CODE})")
            appendLine()
            append(lines)
        }
        setContentView(view)
    }
}
