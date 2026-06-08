package com.earthyway.controller;

import com.earthyway.model.User;
import com.earthyway.model.Vehicle;
import com.earthyway.service.UserService;
import com.earthyway.service.RatingService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.Map;
import java.util.UUID;

@WebServlet(urlPatterns = { "/profile", "/submit-rating" })
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 10)
public class ProfileController extends HttpServlet {
    private final UserService userService = new UserService();
    private final RatingService ratingService = new RatingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/profile".equals(path)) {
            User freshUser = userService.getUserById(user.getUserId());
            session.setAttribute("currentUser", freshUser);

            Map<String, Object> stats = userService.getUserStats(freshUser);
            req.setAttribute("stats", stats);

            if (freshUser.isDriver()) {
                Vehicle v = userService.getVehicleByOwner(freshUser.getUserId());
                req.setAttribute("vehicle", v);
            }

            req.setAttribute("ratings", ratingService.getRatingsForUser(freshUser.getUserId()));

            req.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/profile".equals(path)) {
            handleProfileUpdate(req, resp, user, session);
        } else if ("/submit-rating".equals(path)) {
            handleSubmitRating(req, resp, user);
        }
    }

    private void handleProfileUpdate(HttpServletRequest req, HttpServletResponse resp, User user, HttpSession session)
            throws ServletException, IOException {
        String name = req.getParameter("name");
        String phone = req.getParameter("phone");

        user.setName(name);
        user.setPhone(phone);

        // Process profile avatar upload if present
        try {
            Part filePart = req.getPart("avatarFile");
            if (filePart != null && filePart.getSize() > 0) {
                String contentType = filePart.getContentType();
                if (contentType != null && (contentType.contains("image/jpeg") || contentType.contains("image/png")
                        || contentType.contains("image/gif"))) {
                    String uploadPath = req.getServletContext().getRealPath("/uploads");
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        uploadDir.mkdirs();
                    }

                    String ext = contentType.contains("png") ? ".png" : contentType.contains("gif") ? ".gif" : ".jpg";
                    String fileName = UUID.randomUUID().toString() + ext;
                    filePart.write(uploadPath + File.separator + fileName);

                    user.setAvatarPath(req.getContextPath() + "/uploads/" + fileName);
                } else {
                    req.setAttribute("errorMessage", "Only JPEG, PNG, or GIF files are allowed.");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        boolean success = userService.updateUserProfile(user);

        // Update vehicle details if driver
        if (success && user.isDriver()) {
            String make = req.getParameter("vehicleMake");
            String model = req.getParameter("vehicleModel");
            String color = req.getParameter("vehicleColor");
            String fuelType = req.getParameter("vehicleFuelType");
            String plate = req.getParameter("vehiclePlate");
            String seatsStr = req.getParameter("vehicleSeats");
            String trunkSize = req.getParameter("vehicleTrunk");

            if (make != null && !make.trim().isEmpty() && seatsStr != null) {
                int seats = Integer.parseInt(seatsStr);
                Vehicle vehicle = new Vehicle(0, user.getUserId(), make.trim(), model.trim(), color.trim(), fuelType,
                        plate.trim(), seats, trunkSize);
                userService.saveOrUpdateVehicle(vehicle);
            }
        }

        if (success) {
            session.setAttribute("currentUser", userService.getUserById(user.getUserId()));
            resp.sendRedirect(req.getContextPath() + "/profile?success=Profile updated successfully.");
        } else {
            req.setAttribute("errorMessage", "Failed to update profile details.");
            doGet(req, resp);
        }
    }

    private void handleSubmitRating(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String rideIdStr = req.getParameter("rideId");
        String scoreStr = req.getParameter("score");
        String comment = req.getParameter("comment");

        if (rideIdStr != null && scoreStr != null) {
            try {
                int rideId = Integer.parseInt(rideIdStr);
                int score = Integer.parseInt(scoreStr);
                boolean success = ratingService.submitRating(rideId, user.getUserId(), score, comment);
                if (success) {
                    resp.sendRedirect(
                            req.getContextPath() + "/dashboard?success=Thank you for rating your travel buddy!");
                    return;
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        resp.sendRedirect(req.getContextPath() + "/dashboard?error=Failed to submit rating.");
    }
}
