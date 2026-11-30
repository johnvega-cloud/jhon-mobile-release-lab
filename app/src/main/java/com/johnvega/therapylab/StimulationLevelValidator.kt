package com.johnvega.therapylab

/**
 * Lab-only business rule (fictional, not medical software).
 *
 * A patient app lets the user adjust a stimulation level. The rule protects
 * the patient from unsafe requests:
 *  - the level must stay between [MIN_LEVEL] and [MAX_LEVEL];
 *  - one adjustment may not move the level by more than [MAX_STEP].
 *
 * The unit tests for this class are what the PR pipeline runs. Breaking the
 * rule on purpose and watching the pipeline block the merge is the demo.
 */
object StimulationLevelValidator {

    const val MIN_LEVEL = 0
    const val MAX_LEVEL = 10
    const val MAX_STEP = 2

    sealed class Result {
        data class Accepted(val level: Int) : Result()
        data class Rejected(val reason: String) : Result()
    }

    fun validate(current: Int, requested: Int): Result {
        if (current !in MIN_LEVEL..MAX_LEVEL) {
            return Result.Rejected("Current level $current is outside $MIN_LEVEL..$MAX_LEVEL")
        }
        if (requested !in MIN_LEVEL..MAX_LEVEL) {
            return Result.Rejected("Requested level $requested is outside $MIN_LEVEL..$MAX_LEVEL")
        }
        val step = kotlin.math.abs(requested - current)
        if (step > MAX_STEP) {
            return Result.Rejected("A change of $step exceeds the maximum step of $MAX_STEP")
        }
        return Result.Accepted(requested)
    }
}
