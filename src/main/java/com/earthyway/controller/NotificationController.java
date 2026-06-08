package com.earthyway.controller;

import com.earthyway.model.Notification;
import com.earthyway.model.User;
import com.earthyway.service.NotificationService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/notifications")
public class NotificationController extends HttpServlet {
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("currentUser");

        List<Notification> list = notificationService.getNotificationsByUser(user.getUserId());
        req.setAttribute("notifications", list);

        // Mark all as read after fetching
        notificationService.markAllAsRead(user.getUserId());

        req.getRequestDispatcher("/WEB-INF/views/notifications.jsp").forward(req, resp);
    }
}
