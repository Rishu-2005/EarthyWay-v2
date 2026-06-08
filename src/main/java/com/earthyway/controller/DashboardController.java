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
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/dashboard")
public class DashboardController extends HttpServlet {
    private final UserService userService = new UserService();
    private final RideService rideService = new RideService();
    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("currentUser");

        // Fetch User Statistics
        Map<String, Object> stats = userService.getUserStats(user);
        req.setAttribute("stats", stats);

        if (user.isDriver()) {
            // Get published rides for driver
            List<Ride> myRides = rideService.getRidesByDriver(user.getUserId());
            req.setAttribute("myRides", myRides);
            // Get passenger bookings on driver's rides
            List<Booking> passengerBookings = bookingService.getBookingsByDriver(user.getUserId());
            req.setAttribute("passengerBookings", passengerBookings);
        } else {
            // Get passenger's bookings
            List<Booking> myBookings = bookingService.getBookingsByPassenger(user.getUserId());
            req.setAttribute("myBookings", myBookings);
            // Also suggest upcoming rides
            List<Ride> availableRides = rideService.getAllRides();
            req.setAttribute("availableRides", availableRides);
        }

        req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
    }
}
