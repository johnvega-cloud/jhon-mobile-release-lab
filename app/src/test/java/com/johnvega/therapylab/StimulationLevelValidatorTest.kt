package com.johnvega.therapylab

import com.johnvega.therapylab.StimulationLevelValidator.Result
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class StimulationLevelValidatorTest {

    @Test
    fun `small increase is accepted`() {
        assertEquals(Result.Accepted(5), StimulationLevelValidator.validate(4, 5))
    }

    @Test
    fun `change equal to the maximum step is accepted`() {
        assertEquals(Result.Accepted(6), StimulationLevelValidator.validate(4, 6))
        assertEquals(Result.Accepted(2), StimulationLevelValidator.validate(4, 2))
    }

    @Test
    fun `change larger than the maximum step is rejected`() {
        assertTrue(StimulationLevelValidator.validate(4, 7) is Result.Rejected)
        assertTrue(StimulationLevelValidator.validate(7, 4) is Result.Rejected)
    }

    @Test
    fun `requested level above the maximum is rejected`() {
        assertTrue(StimulationLevelValidator.validate(10, 11) is Result.Rejected)
    }

    @Test
    fun `requested level below the minimum is rejected`() {
        assertTrue(StimulationLevelValidator.validate(0, -1) is Result.Rejected)
    }

    @Test
    fun `current level out of range is rejected`() {
        assertTrue(StimulationLevelValidator.validate(12, 10) is Result.Rejected)
    }

    @Test
    fun `boundaries are valid levels`() {
        assertEquals(Result.Accepted(0), StimulationLevelValidator.validate(1, 0))
        assertEquals(Result.Accepted(10), StimulationLevelValidator.validate(9, 10))
    }
}
