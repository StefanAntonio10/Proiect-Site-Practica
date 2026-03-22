package org.example.mypracticepal.common;

import java.time.LocalDate;

public final class ApplicationPolicy {

    private ApplicationPolicy() {
    }

    public static int normalizeCapacity(Integer maxStudents) {
        if (maxStudents == null || maxStudents < 1) {
            return 1;
        }
        return maxStudents;
    }

    public static boolean isDeadlineExpired(LocalDate today, LocalDate deadline) {
        if (today == null || deadline == null) {
            return false;
        }
        return today.isAfter(deadline);
    }

    public static boolean hasRemainingSeats(long acceptedCount, Integer maxStudents) {
        return acceptedCount < normalizeCapacity(maxStudents);
    }

    public static boolean canApply(LocalDate today,
                                   LocalDate jobDeadline,
                                   LocalDate globalDeadline,
                                   boolean alreadyAcceptedElsewhere,
                                   long acceptedCount,
                                   Integer maxStudents) {
        if (alreadyAcceptedElsewhere) {
            return false;
        }
        if (isDeadlineExpired(today, jobDeadline)) {
            return false;
        }
        if (isDeadlineExpired(today, globalDeadline)) {
            return false;
        }
        return hasRemainingSeats(acceptedCount, maxStudents);
    }
}
