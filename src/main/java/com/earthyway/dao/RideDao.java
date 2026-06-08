package com.earthyway.dao;

import com.earthyway.model.Ride;
import com.earthyway.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class RideDao {

    public boolean createRide(Ride ride) {
        String sql = "INSERT INTO Rides (driver_id, source, destination, ride_date, seats_available, fare, " +
                     "source_lat, source_lng, dest_lat, dest_lng, source_point, dest_point, ride_rules, distance_km, route_polyline) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, POINT(?, ?), POINT(?, ?), ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, ride.getDriverId());
            stmt.setString(2, ride.getSource());
            stmt.setString(3, ride.getDestination());
            stmt.setTimestamp(4, Timestamp.valueOf(ride.getRideDate()));
            stmt.setInt(5, ride.getSeatsAvailable());
            stmt.setBigDecimal(6, ride.getFare());
            stmt.setDouble(7, ride.getSourceLat());
            stmt.setDouble(8, ride.getSourceLng());
            stmt.setDouble(9, ride.getDestLat());
            stmt.setDouble(10, ride.getDestLng());
            stmt.setDouble(11, ride.getSourceLng()); // POINT(lng, lat)
            stmt.setDouble(12, ride.getSourceLat());
            stmt.setDouble(13, ride.getDestLng());
            stmt.setDouble(14, ride.getDestLat());
            stmt.setString(15, ride.getRideRules());
            stmt.setDouble(16, ride.getDistanceKm());
            stmt.setString(17, ride.getRoutePolyline());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Ride getRideById(int rideId) {
        String sql = "SELECT r.*, u.name as driver_name, u.phone as driver_phone FROM Rides r " +
                     "JOIN Users u ON r.driver_id = u.user_id WHERE r.ride_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, rideId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRowToRide(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Ride> searchRides(String source, String destination, String dateStr) {
        // Traditional fallback search
        List<Ride> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT r.*, u.name as driver_name, u.phone as driver_phone FROM Rides r " +
            "JOIN Users u ON r.driver_id = u.user_id " +
            "WHERE r.seats_available > 0 AND r.ride_date >= NOW()"
        );

        boolean hasSource = source != null && !source.trim().isEmpty();
        boolean hasDest = destination != null && !destination.trim().isEmpty();
        boolean hasDate = dateStr != null && !dateStr.trim().isEmpty();

        if (hasSource) sql.append(" AND LOWER(r.source) LIKE LOWER(?)");
        if (hasDest) sql.append(" AND LOWER(r.destination) LIKE LOWER(?)");
        if (hasDate) sql.append(" AND DATE(r.ride_date) = DATE(?)");

        sql.append(" ORDER BY r.ride_date ASC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            
            int index = 1;
            if (hasSource) stmt.setString(index++, "%" + source.trim() + "%");
            if (hasDest) stmt.setString(index++, "%" + destination.trim() + "%");
            if (hasDate) stmt.setString(index++, dateStr.trim());

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToRide(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Proximity Search using ST_Distance_Sphere geo algorithm.
     */
    public List<Ride> searchRidesProximity(double pSrcLat, double pSrcLng, double pDestLat, double pDestLng, String dateStr, double radiusKm) {
        List<Ride> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT r.*, u.name as driver_name, u.phone as driver_phone, " +
            "(ST_Distance_Sphere(r.source_point, POINT(?, ?)) / 1000.0) as dist_source, " +
            "(ST_Distance_Sphere(r.dest_point, POINT(?, ?)) / 1000.0) as dist_dest " +
            "FROM Rides r JOIN Users u ON r.driver_id = u.user_id " +
            "WHERE r.seats_available > 0 AND r.ride_date >= NOW() "
        );

        boolean hasDate = dateStr != null && !dateStr.trim().isEmpty();
        if (hasDate) {
            sql.append(" AND DATE(r.ride_date) = DATE(?) ");
        }

        // Bounding box + distance prefilter using HAVING
        sql.append(" HAVING dist_source <= ? AND dist_dest <= ? ");
        sql.append(" ORDER BY (dist_source + dist_dest) ASC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            
            stmt.setDouble(1, pSrcLng); // POINT(lng, lat)
            stmt.setDouble(2, pSrcLat);
            stmt.setDouble(3, pDestLng);
            stmt.setDouble(4, pDestLat);
            
            int paramIndex = 5;
            if (hasDate) {
                stmt.setString(paramIndex++, dateStr.trim());
            }
            
            stmt.setDouble(paramIndex++, radiusKm);
            stmt.setDouble(paramIndex++, radiusKm);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Ride r = mapRowToRide(rs);
                    double dSrc = rs.getDouble("dist_source");
                    double dDest = rs.getDouble("dist_dest");
                    r.setDistanceToPassengerSource(dSrc);
                    r.setDistanceToPassengerDest(dDest);
                    r.setDetourKm(dSrc + dDest);
                    
                    // Score formula: Endpoint/Route proximity + Closeness of departure time
                    double score = 100.0 - (dSrc + dDest);
                    r.setMatchScore(Math.max(0.0, score));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Ride> getAllRides() {
        List<Ride> list = new ArrayList<>();
        String sql = "SELECT r.*, u.name as driver_name, u.phone as driver_phone FROM Rides r " +
                     "JOIN Users u ON r.driver_id = u.user_id ORDER BY r.ride_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRowToRide(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Ride> getRidesByDriver(int driverId) {
        List<Ride> list = new ArrayList<>();
        String sql = "SELECT r.*, u.name as driver_name, u.phone as driver_phone FROM Rides r " +
                     "JOIN Users u ON r.driver_id = u.user_id WHERE r.driver_id = ? ORDER BY r.ride_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, driverId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToRide(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean decrementAvailableSeats(int rideId, int count, Connection conn) throws SQLException {
        String sql = "UPDATE Rides SET seats_available = seats_available - ? WHERE ride_id = ? AND seats_available >= ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, count);
            stmt.setInt(2, rideId);
            stmt.setInt(3, count);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean incrementAvailableSeats(int rideId, int count, Connection conn) throws SQLException {
        String sql = "UPDATE Rides SET seats_available = seats_available + ? WHERE ride_id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, count);
            stmt.setInt(2, rideId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean deleteRide(int rideId) {
        String sql = "DELETE FROM Rides WHERE ride_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, rideId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateRideCoordinates(Ride ride) {
        String sql = "UPDATE Rides SET source_lat = ?, source_lng = ?, dest_lat = ?, dest_lng = ?, " +
                     "source_point = POINT(?, ?), dest_point = POINT(?, ?), distance_km = ?, route_polyline = ? " +
                     "WHERE ride_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setDouble(1, ride.getSourceLat());
            stmt.setDouble(2, ride.getSourceLng());
            stmt.setDouble(3, ride.getDestLat());
            stmt.setDouble(4, ride.getDestLng());
            stmt.setDouble(5, ride.getSourceLng());
            stmt.setDouble(6, ride.getSourceLat());
            stmt.setDouble(7, ride.getDestLng());
            stmt.setDouble(8, ride.getDestLat());
            stmt.setDouble(9, ride.getDistanceKm());
            stmt.setString(10, ride.getRoutePolyline());
            stmt.setInt(11, ride.getRideId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Ride mapRowToRide(ResultSet rs) throws SQLException {
        Ride r = new Ride(
            rs.getInt("ride_id"),
            rs.getInt("driver_id"),
            rs.getString("source"),
            rs.getString("destination"),
            rs.getTimestamp("ride_date").toLocalDateTime(),
            rs.getInt("seats_available"),
            rs.getBigDecimal("fare"),
            rs.getDouble("source_lat"),
            rs.getDouble("source_lng"),
            rs.getDouble("dest_lat"),
            rs.getDouble("dest_lng"),
            rs.getString("ride_rules"),
            rs.getDouble("distance_km"),
            rs.getString("route_polyline")
        );
        r.setDriverName(rs.getString("driver_name"));
        r.setDriverPhone(rs.getString("driver_phone"));
        return r;
    }
}
