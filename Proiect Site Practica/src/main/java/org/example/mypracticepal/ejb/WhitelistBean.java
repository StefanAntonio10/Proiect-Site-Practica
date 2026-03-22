package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.entities.CompanyDomain;

import java.util.List;
import java.util.Locale;

@Stateless
public class WhitelistBean {

    @PersistenceContext
    private EntityManager entityManager;

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void addDomain(String domain) {
        String formattedDomain = normalizeDomain(domain);
        if (formattedDomain == null) {
            return;
        }
        Long existing = entityManager.createQuery(
                        "SELECT COUNT(d) FROM CompanyDomain d WHERE d.domain = :domain",
                        Long.class)
                .setParameter("domain", formattedDomain)
                .getSingleResult();
        if (existing == null || existing == 0L) {
            entityManager.persist(new CompanyDomain(formattedDomain));
            entityManager.flush();
        }
    }

    public List<CompanyDomain> getAllDomains() {
        return entityManager.createQuery("SELECT d FROM CompanyDomain d ORDER BY d.domain", CompanyDomain.class)
                .getResultList();
    }

    public boolean isDomainAllowed(String email) {
        String emailLower = normalizeEmail(email);
        if (emailLower == null) {
            return false;
        }

        if (emailLower.endsWith("@ulbsibiu.ro")) {
            return true;
        }
        int atIndex = emailLower.lastIndexOf('@');
        if (atIndex < 0) {
            return false;
        }
        String domain = emailLower.substring(atIndex);
        Long count = entityManager.createQuery(
                        "SELECT COUNT(d) FROM CompanyDomain d WHERE d.domain = :domain",
                        Long.class)
                .setParameter("domain", domain)
                .getSingleResult();
        return count != null && count > 0;
    }

    public void deleteDomain(Long id) {
        CompanyDomain cd = entityManager.find(CompanyDomain.class, id);
        if (cd != null) {
            entityManager.remove(cd);
            entityManager.flush();
        }
    }

    private String normalizeDomain(String domain) {
        if (domain == null) {
            return null;
        }
        String formattedDomain = domain.trim().toLowerCase(Locale.ROOT);
        if (formattedDomain.isEmpty()) {
            return null;
        }
        if (!formattedDomain.startsWith("@")) {
            formattedDomain = "@" + formattedDomain;
        }
        return formattedDomain.contains(".") ? formattedDomain : null;
    }

    private String normalizeEmail(String email) {
        if (email == null) {
            return null;
        }
        String normalized = email.trim().toLowerCase(Locale.ROOT);
        return normalized.isEmpty() ? null : normalized;
    }
}
