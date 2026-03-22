package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.example.mypracticepal.common.FileUploadUtil;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;

@WebServlet(name = "ImportStudents", value = "/ImportStudents")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
public class ImportStudents extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");
        if (sessionUser == null || !"ADMIN".equals(sessionUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Part filePart = request.getPart("studentsFile");
        if (filePart == null || filePart.getSize() == 0) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=missing_students_file");
            return;
        }
        if (!FileUploadUtil.isSpreadsheet(filePart)) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=invalid_students_file");
            return;
        }

        try (InputStream inputStream = filePart.getInputStream();
             Workbook workbook = WorkbookFactory.create(inputStream)) {
            DataFormatter formatter = new DataFormatter(Locale.ROOT);
            Sheet sheet = workbook.getSheetAt(0);
            boolean firstRow = true;

            for (Row row : sheet) {
                String emailRaw = cellValue(row, 1, formatter);
                String fullName = cellValue(row, 2, formatter);
                String password = cellValue(row, 3, formatter);
                Integer studyYear = parseInteger(cellValue(row, 4, formatter));
                String departmentGrade = trimToNull(cellValue(row, 5, formatter));

                if (firstRow && isHeaderRow(emailRaw, fullName, password)) {
                    firstRow = false;
                    continue;
                }
                firstRow = false;

                if (isAllBlank(emailRaw, fullName, password)) {
                    continue;
                }

                String email = normalizeEmail(emailRaw);
                if (!isEmailLike(email)) {
                    continue;
                }

                if (password == null || password.isBlank()) {
                    password = email;
                }
                if (fullName == null) {
                    fullName = email;
                }

                User user = userBean.findByEmail(email);
                if (user == null) {
                    UserDto userDto = new UserDto(null, fullName, email, password, null);
                    try {
                        user = userBean.createUser(userDto);
                    } catch (Exception ignored) {
                        user = null;
                    }
                }

                if (user != null) {
                    userBean.updateDepartmentStudentData(email, studyYear, departmentGrade);
                }
            }
        } catch (Exception ignored) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=students_import_failed");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/AdminDashboard?success=students_imported");
    }

    private static String cellValue(Row row, int index, DataFormatter formatter) {
        if (row == null) {
            return null;
        }
        Cell cell = row.getCell(index);
        if (cell == null) {
            return null;
        }
        return trimToNull(formatter.formatCellValue(cell));
    }

    private static boolean isHeaderRow(String email, String fullName, String password) {
        return isHeaderCell(email) || isHeaderCell(fullName) || isHeaderCell(password);
    }

    private static boolean isHeaderCell(String value) {
        if (value == null) {
            return false;
        }
        String lower = value.toLowerCase(Locale.ROOT);
        return lower.contains("email")
                || lower.contains("full")
                || lower.contains("name")
                || lower.contains("nume")
                || lower.contains("password")
                || lower.contains("parola");
    }

    private static boolean isEmailLike(String email) {
        if (email == null) {
            return false;
        }
        int at = email.indexOf('@');
        int dot = email.lastIndexOf('.');
        return at > 0 && dot > at + 1 && dot < email.length() - 1;
    }

    private static String normalizeEmail(String email) {
        String trimmed = trimToNull(email);
        if (trimmed == null) {
            return null;
        }
        if (!trimmed.contains("@")) {
            trimmed = trimmed + "@ulbsibiu.ro";
        }
        return trimmed.toLowerCase(Locale.ROOT);
    }

    private static Integer parseInteger(String raw) {
        if (raw == null) {
            return null;
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private static boolean isAllBlank(String... values) {
        for (String value : values) {
            if (value != null && !value.isBlank()) {
                return false;
            }
        }
        return true;
    }

    private static String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
