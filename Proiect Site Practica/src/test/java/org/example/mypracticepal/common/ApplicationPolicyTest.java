package org.example.mypracticepal.common;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertEquals;

class ApplicationPolicyTest {

    @Test
    void normalizeCapacityShouldFallbackToOne() {
        assertEquals(1, ApplicationPolicy.normalizeCapacity(null));
        assertEquals(1, ApplicationPolicy.normalizeCapacity(0));
        assertEquals(2, ApplicationPolicy.normalizeCapacity(2));
    }

    @Test
    void canApplyShouldBeFalseWhenStudentAlreadyAccepted() {
        LocalDate today = LocalDate.of(2026, 3, 20);
        boolean result = ApplicationPolicy.canApply(
                today,
                today.plusDays(1),
                today.plusDays(1),
                true,
                0,
                1
        );
        assertFalse(result);
    }

    @Test
    void canApplyShouldBeFalseWhenJobDeadlinePassed() {
        LocalDate today = LocalDate.of(2026, 3, 20);
        boolean result = ApplicationPolicy.canApply(
                today,
                today.minusDays(1),
                today.plusDays(5),
                false,
                0,
                2
        );
        assertFalse(result);
    }

    @Test
    void canApplyShouldBeFalseWhenGlobalDeadlinePassed() {
        LocalDate today = LocalDate.of(2026, 3, 20);
        boolean result = ApplicationPolicy.canApply(
                today,
                today.plusDays(2),
                today.minusDays(1),
                false,
                0,
                2
        );
        assertFalse(result);
    }

    @Test
    void canApplyShouldBeFalseWhenCapacityReached() {
        LocalDate today = LocalDate.of(2026, 3, 20);
        boolean result = ApplicationPolicy.canApply(
                today,
                today.plusDays(2),
                null,
                false,
                3,
                3
        );
        assertFalse(result);
    }

    @Test
    void canApplyShouldBeTrueWhenAllRulesPass() {
        LocalDate today = LocalDate.of(2026, 3, 20);
        boolean result = ApplicationPolicy.canApply(
                today,
                today.plusDays(2),
                today.plusDays(10),
                false,
                1,
                3
        );
        assertTrue(result);
    }
}
