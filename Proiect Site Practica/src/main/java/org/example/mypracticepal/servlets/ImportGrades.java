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
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;

@WebServlet(name = "ImportGrades", value = "/ImportGrades")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
public class ImportGrades extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Inject
    private ApplicationBean applicationBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Part filePart = request.getPart("gradesFile");
        if (filePart == null || filePart.getSize() == 0) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=missing_grades_file");
            return;
        }
        if (!FileUploadUtil.isSpreadsheet(filePart)) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=invalid_grades_file");
            return;
        }

        try (InputStream inputStream = filePart.getInputStream();
             Workbook workbook = WorkbookFactory.create(inputStream)) {
            DataFormatter formatter = new DataFormatter(Locale.ROOT);
            Sheet sheet = workbook.getSheetAt(0);
            boolean firstRow = true;

            for (Row row : sheet) {
                String email = normalizeEmail(cellValue(row, 0, formatter));
                String finalGrade = trimToNull(cellValue(row, 1, formatter));
                Integer studyYear = parseInteger(cellValue(row, 2, formatter));
                String departmentGrade = trimToNull(cellValue(row, 3, formatter));

                if (firstRow && looksLikeHeader(email, finalGrade, studyYear, departmentGrade)) {
                    firstRow = false;
                    continue;
                }
                firstRow = false;

                if (email == null) {
                    continue;
                }

                User student = userBean.findByEmail(email);
                if (student == null) {
                    continue;
                }

                userBean.updateDepartmentStudentData(email, studyYear, departmentGrade);
                if (finalGrade != null) {
                    applicationBean.assignFinalGradeForAcceptedStudent(student.getId(), finalGrade);
                }
            }
        } catch (Exception ignored) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=grades_import_failed");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/AdminDashboard?success=grades_imported");
    }

    private static String cellValue(Row row, int index, DataFormatter formatter) {
        if (row == null) {
            return null;
        }
        Cell cell = row.getCell(index);
        if (cell == null) {
            return null;
        }
        return formatter.formatCellValue(cell);
    }

    private String normalizeEmail(String raw) {
        String value = trimToNull(raw);
        if (value == null) {
            return null;
        }
        String lowered = value.toLowerCase(Locale.ROOT);
        if (!lowered.contains("@")) {
            lowered = lowered + "@ulbsibiu.ro";
        }
        return lowered;
    }

    private boolean looksLikeHeader(String email, String finalGrade, Integer studyYear, String departmentGrade) {
        return containsKeyword(email, "email")
                || containsKeyword(finalGrade, "grade")
                || containsKeyword(departmentGrade, "department")
                || containsKeyword(departmentGrade, "nota")
                || containsKeyword(String.valueOf(studyYear), "year");
    }

    private boolean containsKeyword(String value, String keyword) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(keyword);
    }

    private Integer parseInteger(String raw) {
        String value = trimToNull(raw);
        if (value == null) {
            return null;
        }
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return null;
        }
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
