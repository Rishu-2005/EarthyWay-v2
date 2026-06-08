package com.earthyway.dao;

import com.earthyway.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class GeocodeCacheDao {

    public double[] getCachedCoords(String placeName) {
        if (placeName == null || placeName.trim().isEmpty()) return null;
        String normalized = placeName.trim().toLowerCase();
        String sql = "SELECT latitude, longitude FROM GeocodeCache WHERE LOWER(place_name) = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, normalized);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new double[]{rs.getDouble("latitude"), rs.getDouble("longitude")};
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public void cacheCoords(String placeName, double lat, double lon) {
        if (placeName == null || placeName.trim().isEmpty()) return;
        String normalized = placeName.trim();
        String sql = "INSERT INTO GeocodeCache (place_name, latitude, longitude) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE latitude = ?, longitude = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, normalized);
            stmt.setDouble(2, lat);
            stmt.setDouble(3, lon);
            stmt.setDouble(4, lat);
            stmt.setDouble(5, lon);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
