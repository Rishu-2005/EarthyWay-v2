package com.earthyway.service;

import com.earthyway.dao.NotificationDao;
import com.earthyway.model.Notification;

import java.util.List;

public class NotificationService {
    private final NotificationDao notificationDao = new NotificationDao();

    public boolean createNotification(int userId, String message) {
        Notification notif = new Notification(0, userId, message, false, null);
        return notificationDao.createNotification(notif);
    }

    public List<Notification> getNotificationsByUser(int userId) {
        return notificationDao.getNotificationsByUser(userId);
    }

    public boolean markAllAsRead(int userId) {
        return notificationDao.markAllAsRead(userId);
    }
}
