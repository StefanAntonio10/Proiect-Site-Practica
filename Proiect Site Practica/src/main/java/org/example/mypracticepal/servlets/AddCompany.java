package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.WhitelistBean;

import java.io.IOException;

@WebServlet(name = "AddCompany", value = "/AddCompany")
public class AddCompany extends HttpServlet {

    @Inject
    private WhitelistBean whitelistBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        String domain = request.getParameter("domain");
        if (domain != null && !domain.trim().isEmpty()) {
            String formattedDomain = domain.trim().toLowerCase();
            if (!formattedDomain.startsWith("@")) {
                formattedDomain = "@" + formattedDomain;
            }
            whitelistBean.addDomain(formattedDomain);
        }

        response.sendRedirect(request.getContextPath() + "/AdminDashboard");
    }
}
