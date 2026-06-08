package com.earthyway.service;

import com.earthyway.dao.BookingDao;
import com.earthyway.dao.RideDao;
import com.earthyway.dao.NotificationDao;
import com.earthyway.model.Booking;
import com.earthyway.model.Notification;
import com.earthyway.model.Ride;
import com.earthyway.util.DBConnection;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public class BookingService {
    private final BookingDao bookingDao = new BookingDao();
    private final RideDao rideDao = new RideDao();
    private final NotificationDao notificationDao = new NotificationDao();

    /**
     * Atomically books seats for a ride.
     * Prevents overbooking using database transactions and atomic seat checks.
     */
    public boolean bookRide(int rideId, int passengerId, int seatsToBook) throws Exception {
        if (seatsToBook <= 0) {
            throw new IllegalArgumentException("Must book at least 1 seat.");
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start Transaction

            // Lock ride for update if necessary, or check seats atomically
            Ride ride = rideDao.getRideById(rideId);
            if (ride == null) {
                throw new Exception("Ride not found.");
            }

            if (ride.getSeatsAvailable() < seatsToBook) {
                throw new Exception("Not enough available seats! Requested: " + seatsToBook + ", Available: " + ride.getSeatsAvailable());
            }

            // Decrement seats available atomically
            boolean seatsUpdated = rideDao.decrementAvailableSeats(rideId, seatsToBook, conn);
            if (!seatsUpdated) {
                throw new Exception("Failed to reserve seats. Overbooking prevented.");
            }

            // Create Booking record
            Booking booking = new Booking(0, rideId, passengerId, seatsToBook, "CONFIRMED", null);
            boolean bookingCreated = bookingDao.createBooking(booking, conn);
            if (!bookingCreated) {
                throw new Exception("Failed to create booking.");
            }

            // Transaction Succeeded, commit it
            conn.commit();

            // In-app notifications (triggered after success)
            Notification pNotif = new Notification(0, passengerId, 
                "Successfully booked " + seatsToBook + " seat(s) for ride from " + ride.getSource() + " to " + ride.getDestination() + ".", 
                false, null);
            notificationDao.createNotification(pNotif);

            Notification dNotif = new Notification(0, ride.getDriverId(), 
                "A new booking of " + seatsToBook + " seat(s) was made on your ride from " + ride.getSource() + " to " + ride.getDestination() + ".", 
                false, null);
            notificationDao.createNotification(dNotif);

            // Stub methods for SMS/Email notifications
            sendSMSNotification(passengerId, "Your ride is confirmed!");
            sendEmailNotification(passengerId, "EarthyWay Booking Confirmation Details...");

            return true;

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback(); // Rollback transaction on failure
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    /**
     * Cancels an existing booking and releases the reserved seats back.
     */
    public boolean cancelBooking(int bookingId) {
        Connection conn = null;
        try {
            Booking booking = bookingDao.getBookingById(bookingId);
            if (booking == null || "CANCELLED".equalsIgnoreCase(booking.getStatus())) {
                return false;
            }

            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start Transaction

            // Release seats back to the ride
            boolean seatsUpdated = rideDao.incrementAvailableSeats(booking.getRideId(), booking.getSeatsBooked(), conn);
            if (!seatsUpdated) {
                throw new Exception("Failed to return seats to the ride.");
            }

            // Cancel the booking status
            boolean statusUpdated = bookingDao.updateBookingStatus(bookingId, "CANCELLED", conn);
            if (!statusUpdated) {
                throw new Exception("Failed to cancel booking status.");
            }

            conn.commit();

            // In-app notifications
            Notification pNotif = new Notification(0, booking.getPassengerId(), 
                "Your booking for ride from " + booking.getSource() + " to " + booking.getDestination() + " has been cancelled.", 
                false, null);
            notificationDao.createNotification(pNotif);

            Ride ride = rideDao.getRideById(booking.getRideId());
            if (ride != null) {
                Notification dNotif = new Notification(0, ride.getDriverId(), 
                    "A passenger cancelled booking of " + booking.getSeatsBooked() + " seat(s) on your ride from " + ride.getSource() + " to " + ride.getDestination() + ".", 
                    false, null);
                notificationDao.createNotification(dNotif);
            }

            return true;

        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    public List<Booking> getBookingsByPassenger(int passengerId) {
        return bookingDao.getBookingsByPassenger(passengerId);
    }

    public List<Booking> getBookingsByDriver(int driverId) {
        return bookingDao.getBookingsByDriver(driverId);
    }

    public List<Booking> getAllBookings() {
        return bookingDao.getAllBookings();
    }

    // Stub Notifications
    private void sendSMSNotification(int userId, String message) {
        // TODO: Integrate actual SMS gateway (e.g. Twilio)
        System.out.println("[SMS Sent to User " + userId + "]: " + message);
    }

    private void sendEmailNotification(int userId, String message) {
        // TODO: Integrate actual SMTP mail sender
        System.out.println("[Email Sent to User " + userId + "]: " + message);
    }
}
