package org.example.mypracticepal.common;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class PasswordUtil {

    private static final String PBKDF2_PREFIX = "pbkdf2";
    private static final int SALT_LENGTH = 16;
    private static final int HASH_LENGTH = 32;
    private static final int ITERATIONS = 210_000;
    private static final SecureRandom RANDOM = new SecureRandom();

    public static String hashPassword(String password) {
        if (password == null) {
            throw new IllegalArgumentException("Parola nu poate fi nula.");
        }

        try {
            byte[] salt = new byte[SALT_LENGTH];
            RANDOM.nextBytes(salt);
            byte[] hash = pbkdf2(password.toCharArray(), salt, ITERATIONS, HASH_LENGTH);
            return PBKDF2_PREFIX
                    + "$" + ITERATIONS
                    + "$" + Base64.getEncoder().encodeToString(salt)
                    + "$" + Base64.getEncoder().encodeToString(hash);
        } catch (Exception e) {
            throw new RuntimeException("Eroare la hashing-ul parolei", e);
        }
    }

    public static boolean verifyPassword(String rawPassword, String storedPassword) {
        if (rawPassword == null || storedPassword == null || storedPassword.isBlank()) {
            return false;
        }

        if (storedPassword.startsWith(PBKDF2_PREFIX + "$")) {
            return verifyPbkdf2(rawPassword, storedPassword);
        }

        String legacyHash = legacyHashPassword(rawPassword);
        return MessageDigest.isEqual(
                legacyHash.getBytes(java.nio.charset.StandardCharsets.UTF_8),
                storedPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8)
        );
    }

    public static boolean needsRehash(String storedPassword) {
        if (storedPassword == null || storedPassword.isBlank()) {
            return true;
        }
        if (!storedPassword.startsWith(PBKDF2_PREFIX + "$")) {
            return true;
        }

        String[] parts = storedPassword.split("\\$");
        if (parts.length != 4) {
            return true;
        }

        try {
            return Integer.parseInt(parts[1]) < ITERATIONS;
        } catch (NumberFormatException e) {
            return true;
        }
    }

    private static boolean verifyPbkdf2(String rawPassword, String storedPassword) {
        String[] parts = storedPassword.split("\\$");
        if (parts.length != 4) {
            return false;
        }

        try {
            int iterations = Integer.parseInt(parts[1]);
            byte[] salt = Base64.getDecoder().decode(parts[2]);
            byte[] expectedHash = Base64.getDecoder().decode(parts[3]);
            byte[] actualHash = pbkdf2(rawPassword.toCharArray(), salt, iterations, expectedHash.length);
            return MessageDigest.isEqual(actualHash, expectedHash);
        } catch (Exception e) {
            return false;
        }
    }

    private static byte[] pbkdf2(char[] password, byte[] salt, int iterations, int hashLength) throws Exception {
        PBEKeySpec keySpec = new PBEKeySpec(password, salt, iterations, hashLength * 8);
        try {
            SecretKeyFactory secretKeyFactory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            return secretKeyFactory.generateSecret(keySpec).getEncoded();
        } finally {
            keySpec.clearPassword();
        }
    }

    private static String legacyHashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Eroare la hashing-ul parolei", e);
        }
    }
}
