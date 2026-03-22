package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "DeleteJob", value = "/DeleteJob")
public class DeleteJob extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto userSession = (UserDto) request.getSession().getAttribute("user");

        // 1. Verificare Securitate (Admin sau Company)
        if (userSession == null || (!"ADMIN".equals(userSession.getRole()) && !"COMPANY".equals(userSession.getRole()))) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long jobId = parseId(request.getParameter("jobId"));
        if (jobId != null) {
            if ("ADMIN".equals(userSession.getRole())) {
                // Logica pentru ADMIN
                jobPostingBean.deleteForced(jobId);
            } else {
                // Logica pentru COMPANY
                User company = userBean.findByEmail(userSession.getEmail());
                if (company != null) {
                    jobPostingBean.delete(jobId, company.getId());
                }
            }
        }

        // 2. Redirecționare inteligentă
        String redirectPath = "/Listings";
        if ("COMPANY".equals(userSession.getRole())) {
            redirectPath = "/CompanyDashboard";
        }

        response.sendRedirect(request.getContextPath() + redirectPath);
    }

    private Long parseId(String jobId) {
        if (jobId == null || jobId.trim().isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(jobId);
        } catch (NumberFormatException e) {
            // În cazul în care cineva modifică manual URL-ul sau ID-ul nu este un număr
            System.err.println("Eroare la parsarea ID-ului: " + jobId);
            return null;
        }
    }
}