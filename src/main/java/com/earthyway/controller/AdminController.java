package com.earthyway.controller;

import com.earthyway.model.Booking;
import com.earthyway.model.Ride;
import com.earthyway.model.User;
import com.earthyway.service.BookingService;
import com.earthyway.service.RideService;
import com.earthyway.service.UserService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/admin", "/admin/users/delete", "/admin/rides/delete"})
public class AdminController extends HttpServlet {
    private final UserService userService = new UserService();
    private final RideService rideService = new RideService();
    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/admin".equals(path)) {
            List<User> users = userService.getAllUsers();
            List<Ride> rides = rideService.getAllRides();
            List<Booking> bookings = bookingService.getAllBookings();

            req.setAttribute("users", users);
            req.setAttribute("rides", rides);
            req.setAttribute("bookings", bookings);

            req.getRequestDispatcher("/WEB-INF/views/admin.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/admin/users/delete".equals(path)) {
            int userId = Integer.parseInt(req.getParameter("userId"));
            userService.deleteUser(userId);
            resp.sendRedirect(req.getContextPath() + "/admin?success=User deleted successfully.");
        } else if ("/admin/rides/delete".equals(path)) {
            int rideId = Integer.parseInt(req.getParameter("rideId"));
            rideService.deleteRide(rideId);
            resp.sendRedirect(req.getContextPath() + "/admin?success=Ride deleted successfully.");
        }
    }
}
