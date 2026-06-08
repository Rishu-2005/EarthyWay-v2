package com.earthyway.controller;

import com.earthyway.model.Ride;
import com.earthyway.model.User;
import com.earthyway.model.Vehicle;
import com.earthyway.service.RideService;
import com.earthyway.service.UserService;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet(urlPatterns = {"/rides", "/rides/search", "/rides/details"})
public class RideController extends HttpServlet {
    private final RideService rideService = new RideService();
    private final UserService userService = new UserService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/rides".equals(path)) {
            req.getRequestDispatcher("/WEB-INF/views/publish.jsp").forward(req, resp);
        } else if ("/rides/search".equals(path)) {
            handleSearch(req, resp);
        } else if ("/rides/details".equals(path)) {
            handleDetails(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/rides".equals(path)) {
            handlePublish(req, resp);
        }
    }

    private void handleSearch(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String source = req.getParameter("source");
        String destination = req.getParameter("destination");
        String dateStr = req.getParameter("date");

        // Advanced search uses coordinates behind the scenes
        List<Ride> rides = rideService.searchRides(source, destination, dateStr);
        req.setAttribute("searchResults", rides);
        req.setAttribute("searchSource", source);
        req.setAttribute("searchDestination", destination);
        req.setAttribute("searchDate", dateStr);

        req.getRequestDispatcher("/WEB-INF/views/search.jsp").forward(req, resp);
    }

    private void handleDetails(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        try {
            int rideId = Integer.parseInt(idStr);
            Ride ride = rideService.getRideById(rideId);
            if (ride != null) {
                req.setAttribute("ride", ride);

                // Populate dynamic driver profiles and vehicle specifications
                User driver = userService.getUserById(ride.getDriverId());
                req.setAttribute("driver", driver);

                Map<String, Object> driverStats = userService.getUserStats(driver);
                req.setAttribute("driverStats", driverStats);

                Vehicle vehicle = userService.getVehicleByOwner(ride.getDriverId());
                req.setAttribute("vehicle", vehicle);

                req.getRequestDispatcher("/WEB-INF/views/details.jsp").forward(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/dashboard?error=Ride not found!");
            }
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        }
    }

    private void handlePublish(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) (session != null ? session.getAttribute("currentUser") : null);

        if (user == null || (!user.isDriver() && !user.isAdmin())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Only logged in drivers can publish rides!");
            return;
        }

        String source = req.getParameter("source");
        String destination = req.getParameter("destination");
        String dateStr = req.getParameter("date"); // yyyy-MM-dd'T'HH:mm
        String seatsStr = req.getParameter("seats_available");
        String fareStr = req.getParameter("fare");

        // Extract coordinate details passed by the autocomplete client-side map layer
        String srcLatStr = req.getParameter("source_lat");
        String srcLngStr = req.getParameter("source_lng");
        String dstLatStr = req.getParameter("dest_lat");
        String dstLngStr = req.getParameter("dest_lng");
        String distStr = req.getParameter("distance_km");
        String polyline = req.getParameter("route_polyline");
        String[] rulesArray = req.getParameterValues("rules");

        try {
            LocalDateTime rideDate = LocalDateTime.parse(dateStr, DateTimeFormatter.ISO_LOCAL_DATE_TIME);
            int seats = Integer.parseInt(seatsStr);
            double fare = Double.parseDouble(fareStr);

            double srcLat = 0.0, srcLng = 0.0, dstLat = 0.0, dstLng = 0.0, distance = 0.0;
            if (srcLatStr != null && !srcLatStr.isEmpty()) srcLat = Double.parseDouble(srcLatStr);
            if (srcLngStr != null && !srcLngStr.isEmpty()) srcLng = Double.parseDouble(srcLngStr);
            if (dstLatStr != null && !dstLatStr.isEmpty()) dstLat = Double.parseDouble(dstLatStr);
            if (dstLngStr != null && !dstLngStr.isEmpty()) dstLng = Double.parseDouble(dstLngStr);
            if (distStr != null && !distStr.isEmpty()) distance = Double.parseDouble(distStr);

            String rulesStr = "[]";
            if (rulesArray != null && rulesArray.length > 0) {
                StringBuilder sb = new StringBuilder("[");
                for (int i = 0; i < rulesArray.length; i++) {
                    sb.append("\"").append(rulesArray[i]).append("\"");
                    if (i < rulesArray.length - 1) sb.append(", ");
                }
                sb.append("]");
                rulesStr = sb.toString();
            }

            boolean success = rideService.publishRideWithDetails(user.getUserId(), source, destination, rideDate, seats, fare,
                                                                 srcLat, srcLng, dstLat, dstLng, rulesStr, distance, polyline);
            if (success) {
                resp.sendRedirect(req.getContextPath() + "/dashboard?success=Your green ride is published!");
            } else {
                req.setAttribute("errorMessage", "Failed to publish ride. Verify that you have a Vehicle on file!");
                req.getRequestDispatcher("/WEB-INF/views/publish.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Invalid format or date/seats/fare missing. Note: drivers require a registered vehicle!");
            req.getRequestDispatcher("/WEB-INF/views/publish.jsp").forward(req, resp);
        }
    }
}
