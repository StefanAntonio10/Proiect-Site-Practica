package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.entities.SystemSetting;

import java.time.LocalDate;

@Stateless
public class SystemSettingBean {

    public static final String APPLICATION_DEADLINE_KEY = "application_deadline";

    @PersistenceContext
    private EntityManager entityManager;

    public LocalDate getApplicationDeadline() {
        SystemSetting setting = entityManager.find(SystemSetting.class, APPLICATION_DEADLINE_KEY);
        if (setting == null || setting.getValue() == null || setting.getValue().isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(setting.getValue());
        } catch (Exception ignored) {
            return null;
        }
    }

    public void setApplicationDeadline(LocalDate deadline) {
        SystemSetting setting = entityManager.find(SystemSetting.class, APPLICATION_DEADLINE_KEY);
        String value = deadline == null ? null : deadline.toString();
        if (setting == null) {
            setting = new SystemSetting(APPLICATION_DEADLINE_KEY, value);
            entityManager.persist(setting);
        } else {
            setting.setValue(value);
            entityManager.merge(setting);
        }
    }
}
