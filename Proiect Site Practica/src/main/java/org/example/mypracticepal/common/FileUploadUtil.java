package org.example.mypracticepal.common;

import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;
import java.util.Set;

public final class FileUploadUtil {

    private static final Set<String> ALLOWED_IMAGE_TYPES = Set.of(
            "image/jpeg",
            "image/png",
            "image/gif",
            "image/webp"
    );

    private static final Set<String> ALLOWED_SPREADSHEET_TYPES = Set.of(
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            "application/vnd.ms-excel",
            "application/octet-stream"
    );

    private FileUploadUtil() {
    }

    public static byte[] readImage(Part part) throws IOException {
        if (isEmpty(part) || !isAllowedImageContentType(part.getContentType())) {
            return null;
        }

        byte[] content;
        try (InputStream inputStream = part.getInputStream()) {
            content = inputStream.readAllBytes();
        }
        return hasImageSignature(content) ? content : null;
    }

    public static byte[] readPdf(Part part) throws IOException {
        if (isEmpty(part)) {
            return null;
        }

        String contentType = normalize(part.getContentType());
        if (contentType != null && !"application/pdf".equals(contentType)) {
            return null;
        }

        byte[] content;
        try (InputStream inputStream = part.getInputStream()) {
            content = inputStream.readAllBytes();
        }
        return hasPdfSignature(content) ? content : null;
    }

    public static boolean isSpreadsheet(Part part) {
        if (isEmpty(part)) {
            return false;
        }

        String contentType = normalize(part.getContentType());
        if (contentType != null && !ALLOWED_SPREADSHEET_TYPES.contains(contentType)) {
            return false;
        }

        String fileName = sanitizeFileName(part.getSubmittedFileName());
        String lowerName = fileName.toLowerCase(Locale.ROOT);
        return lowerName.endsWith(".xlsx") || lowerName.endsWith(".xls");
    }

    public static String sanitizeFileName(String fileName) {
        String normalized = normalize(fileName);
        if (normalized == null) {
            return "file";
        }

        StringBuilder safeName = new StringBuilder();
        for (char character : normalized.toCharArray()) {
            if (Character.isLetterOrDigit(character) || character == '.' || character == '-' || character == '_') {
                safeName.append(character);
            } else if (Character.isWhitespace(character)) {
                safeName.append('_');
            }
        }

        if (safeName.length() == 0) {
            return "file";
        }

        if (safeName.length() > 120) {
            return safeName.substring(0, 120);
        }
        return safeName.toString();
    }

    public static String normalizeContentType(String contentType, String fallback) {
        String normalized = normalize(contentType);
        return normalized == null ? fallback : normalized;
    }

    public static boolean isAllowedImageContentType(String contentType) {
        String normalized = normalize(contentType);
        return normalized != null && ALLOWED_IMAGE_TYPES.contains(normalized);
    }

    private static boolean isEmpty(Part part) {
        return part == null || part.getSize() == 0;
    }

    private static boolean hasPdfSignature(byte[] content) {
        return content != null
                && content.length >= 5
                && content[0] == '%'
                && content[1] == 'P'
                && content[2] == 'D'
                && content[3] == 'F'
                && content[4] == '-';
    }

    private static boolean hasImageSignature(byte[] content) {
        return hasPngSignature(content)
                || hasJpegSignature(content)
                || hasGifSignature(content)
                || hasWebpSignature(content);
    }

    private static boolean hasPngSignature(byte[] content) {
        return content != null
                && content.length >= 8
                && (content[0] & 0xFF) == 0x89
                && content[1] == 'P'
                && content[2] == 'N'
                && content[3] == 'G'
                && (content[4] & 0xFF) == 0x0D
                && (content[5] & 0xFF) == 0x0A
                && (content[6] & 0xFF) == 0x1A
                && (content[7] & 0xFF) == 0x0A;
    }

    private static boolean hasJpegSignature(byte[] content) {
        return content != null
                && content.length >= 3
                && (content[0] & 0xFF) == 0xFF
                && (content[1] & 0xFF) == 0xD8
                && (content[2] & 0xFF) == 0xFF;
    }

    private static boolean hasGifSignature(byte[] content) {
        return content != null
                && content.length >= 6
                && content[0] == 'G'
                && content[1] == 'I'
                && content[2] == 'F'
                && content[3] == '8'
                && (content[4] == '7' || content[4] == '9')
                && content[5] == 'a';
    }

    private static boolean hasWebpSignature(byte[] content) {
        return content != null
                && content.length >= 12
                && content[0] == 'R'
                && content[1] == 'I'
                && content[2] == 'F'
                && content[3] == 'F'
                && content[8] == 'W'
                && content[9] == 'E'
                && content[10] == 'B'
                && content[11] == 'P';
    }

    private static String normalize(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim().toLowerCase(Locale.ROOT);
        return trimmed.isEmpty() ? null : trimmed;
    }
}
