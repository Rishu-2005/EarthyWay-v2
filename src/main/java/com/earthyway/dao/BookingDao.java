package com.earthyway.dao;

import com.earthyway.model.Booking;
import com.earthyway.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDao {

    public boolean createBooking(Booking booking, Connection conn) throws SQLException {
        String sql = "INSERT INTO Bookings (ride_id, passenger_id, seats_booked, status) VALUES (?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, booking.getRideId());
            stmt.setInt(2, booking.getPassengerId());
            stmt.setInt(3, booking.getSeatsBooked());
            stmt.setString(4, booking.getStatus());
            int rows = stmt.executeUpdate();
            if (rows > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        booking.setBookingId(rs.getInt(1));
                    }
                }
                return true;
            }
        }
        return false;
    }

    public Booking getBookingById(int bookingId) {
        String sql = "SELECT b.*, u.name as passenger_name, u.phone as passenger_phone, " +
                     "r.source, r.destination, r.ride_date, r.fare, d.name as driver_name FROM Bookings b " +
                     "JOIN Users u ON b.passenger_id = u.user_id " +
                     "JOIN Rides r ON b.ride_id = r.ride_id " +
                     "JOIN Users d ON r.driver_id = d.user_id " +
                     "WHERE b.booking_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, bookingId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRowToBooking(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Booking> getBookingsByPassenger(int passengerId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.name as passenger_name, u.phone as passenger_phone, " +
                     "r.source, r.destination, r.ride_date, r.fare, d.name as driver_name FROM Bookings b " +
                     "JOIN Users u ON b.passenger_id = u.user_id " +
                     "JOIN Rides r ON b.ride_id = r.ride_id " +
                     "JOIN Users d ON r.driver_id = d.user_id " +
                     "WHERE b.passenger_id = ? ORDER BY b.booked_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, passengerId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToBooking(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Booking> getBookingsByDriver(int driverId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.name as passenger_name, u.phone as passenger_phone, " +
                     "r.source, r.destination, r.ride_date, r.fare, d.name as driver_name FROM Bookings b " +
                     "JOIN Users u ON b.passenger_id = u.user_id " +
                     "JOIN Rides r ON b.ride_id = r.ride_id " +
                     "JOIN Users d ON r.driver_id = d.user_id " +
                     "WHERE r.driver_id = ? ORDER BY b.booked_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, driverId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToBooking(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Booking> getBookingsByRide(int rideId) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.name as passenger_name, u.phone as passenger_phone, " +
                     "r.source, r.destination, r.ride_date, r.fare, d.name as driver_name FROM Bookings b " +
                     "JOIN Users u ON b.passenger_id = u.user_id " +
                     "JOIN Rides r ON b.ride_id = r.ride_id " +
                     "JOIN Users d ON r.driver_id = d.user_id " +
                     "WHERE b.ride_id = ? ORDER BY b.booked_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, rideId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToBooking(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.*, u.name as passenger_name, u.phone as passenger_phone, " +
                     "r.source, r.destination, r.ride_date, r.fare, d.name as driver_name FROM Bookings b " +
                     "JOIN Users u ON b.passenger_id = u.user_id " +
                     "JOIN Rides r ON b.ride_id = r.ride_id " +
                     "JOIN Users d ON r.driver_id = d.user_id " +
                     "ORDER BY b.booked_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRowToBooking(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateBookingStatus(int bookingId, String status, Connection conn) throws SQLException {
        String sql = "UPDATE Bookings SET status = ? WHERE booking_id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, bookingId);
            return stmt.executeUpdate() > 0;
        }
    }

    private Booking mapRowToBooking(ResultSet rs) throws SQLException {
        Booking b = new Booking(
            rs.getInt("booking_id"),
            rs.getInt("ride_id"),
            rs.getInt("passenger_id"),
            rs.getInt("seats_booked"),
            rs.getString("status"),
            rs.getTimestamp("booked_at").toLocalDateTime()
        );
        b.setPassengerName(rs.getString("passenger_name"));
        b.setPassengerPhone(rs.getString("passenger_phone"));
        b.setSource(rs.getString("source"));
        b.setDestination(rs.getString("destination"));
        b.setRideDate(rs.getTimestamp("ride_date").toLocalDateTime());
        b.setDriverName(rs.getString("driver_name"));
        b.setFare(rs.getDouble("fare"));
        return b;
    }
}
