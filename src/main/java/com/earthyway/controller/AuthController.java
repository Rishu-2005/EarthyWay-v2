package com.earthyway.controller;

import com.earthyway.model.User;
import com.earthyway.model.Vehicle;
import com.earthyway.service.UserService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(urlPatterns = {"/login", "/register", "/logout", "/reset-password"})
public class AuthController extends HttpServlet {
    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
        } else if ("/register".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
        } else if ("/logout".equals(path)) {
            handleLogout(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            handleLogin(req, resp);
        } else if ("/register".equals(path)) {
            handleRegister(req, resp);
        } else if ("/reset-password".equals(path)) {
            handleResetPassword(req, resp);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        User user = userService.login(email, password);
        if (user != null) {
            HttpSession session = req.getSession(true);
            session.setAttribute("currentUser", user);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } else {
            req.setAttribute("errorMessage", "Invalid email or password!");
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String password = req.getParameter("password");
        String role = req.getParameter("role"); // DRIVER, PASSENGER

        boolean success;
        if ("DRIVER".equalsIgnoreCase(role)) {
            String make = req.getParameter("vehicleMake");
            String model = req.getParameter("vehicleModel");
            String color = req.getParameter("vehicleColor");
            String fuelType = req.getParameter("vehicleFuelType");
            String plate = req.getParameter("vehiclePlate");
            String seatsStr = req.getParameter("vehicleSeats");
            String trunkSize = req.getParameter("vehicleTrunk");
            
            int totalSeats = 4;
            try {
                if (seatsStr != null) totalSeats = Integer.parseInt(seatsStr);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
            
            Vehicle vehicle = new Vehicle(0, 0, make, model, color, fuelType, plate, totalSeats, trunkSize);
            success = userService.registerWithVehicle(name, email, phone, password, role, vehicle);
        } else {
            success = userService.register(name, email, phone, password, role);
        }

        if (success) {
            resp.sendRedirect(req.getContextPath() + "/login?success=Account created successfully. Please login.");
        } else {
            req.setAttribute("errorMessage", "Registration failed. Email might already be in use.");
            req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
        }
    }

    private void handleResetPassword(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        // Stub implementation as requested
        // TODO: Generate token and mail a password reset link.
        resp.sendRedirect(req.getContextPath() + "/login?success=If that email is registered, we sent a password reset link.");
    }

    private void handleLogout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/login?success=Logged out successfully.");
    }
}
