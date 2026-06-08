package com.earthyway.controller;

import com.earthyway.model.User;
import com.earthyway.service.BookingService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(urlPatterns = {"/bookings", "/bookings/cancel"})
public class BookingController extends HttpServlet {
    private final BookingService bookingService = new BookingService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/bookings".equals(path)) {
            handleCreateBooking(req, resp);
        } else if ("/bookings/cancel".equals(path)) {
            handleCancelBooking(req, resp);
        }
    }

    private void handleCreateBooking(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("currentUser");

        String rideIdStr = req.getParameter("rideId");
        String seatsStr = req.getParameter("seats_booked");

        if (rideIdStr == null || seatsStr == null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=Missing booking details.");
            return;
        }

        try {
            int rideId = Integer.parseInt(rideIdStr);
            int seats = Integer.parseInt(seatsStr);

            boolean success = bookingService.bookRide(rideId, user.getUserId(), seats);
            if (success) {
                resp.sendRedirect(req.getContextPath() + "/dashboard?success=Booking confirmed successfully! Travel green.");
            } else {
                resp.sendRedirect(req.getContextPath() + "/rides/details?id=" + rideId + "&error=Booking failed.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            // Pass the exact exception message (e.g. overbooking prevention message) back to details view
            String errorMsg = e.getMessage() != null ? e.getMessage() : "Error occurred during booking.";
            resp.sendRedirect(req.getContextPath() + "/rides/details?id=" + rideIdStr + "&error=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
    }

    private void handleCancelBooking(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String bookingIdStr = req.getParameter("bookingId");
        if (bookingIdStr == null || bookingIdStr.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=Missing booking ID.");
            return;
        }

        try {
            int bookingId = Integer.parseInt(bookingIdStr);
            boolean success = bookingService.cancelBooking(bookingId);
            if (success) {
                resp.sendRedirect(req.getContextPath() + "/dashboard?success=Booking cancelled and seats released.");
            } else {
                resp.sendRedirect(req.getContextPath() + "/dashboard?error=Failed to cancel booking.");
            }
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        }
    }
}
