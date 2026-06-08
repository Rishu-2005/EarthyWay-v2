package com.earthyway.controller;

import com.earthyway.model.User;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/*")
public class SessionFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());

        // Allow static resources
        if (path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/images/") || path.equals("/favicon.ico")) {
            chain.doFilter(request, response);
            return;
        }

        // Publicly accessible endpoints
        boolean isPublicEndpoint = path.equals("/") || path.equals("/index.jsp") || 
                                   path.equals("/login") || path.equals("/register") || 
                                   path.equals("/reset-password");

        HttpSession session = httpRequest.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (isPublicEndpoint) {
            // If logged in and trying to go to landing or login/register, send to dashboard
            if (user != null && (path.equals("/login") || path.equals("/register"))) {
                httpResponse.sendRedirect(httpRequest.getContextPath() + "/dashboard");
                return;
            }
            chain.doFilter(request, response);
            return;
        }

        // Authenticated routes check
        if (user == null) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login?error=Session expired. Please log in.");
            return;
        }

        // Admin-only route checks
        if (path.startsWith("/admin") && !user.isAdmin()) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: Admins only.");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
