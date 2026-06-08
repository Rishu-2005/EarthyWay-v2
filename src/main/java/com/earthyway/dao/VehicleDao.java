package com.earthyway.dao;

import com.earthyway.model.Vehicle;
import com.earthyway.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class VehicleDao {

    public boolean createVehicle(Vehicle vehicle) {
        String sql = "INSERT INTO Vehicles (owner_id, make, model, color, fuel_type, plate, total_seats, trunk_size) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, vehicle.getOwnerId());
            stmt.setString(2, vehicle.getMake());
            stmt.setString(3, vehicle.getModel());
            stmt.setString(4, vehicle.getColor());
            stmt.setString(5, vehicle.getFuelType());
            stmt.setString(6, vehicle.getPlate());
            stmt.setInt(7, vehicle.getTotalSeats());
            stmt.setString(8, vehicle.getTrunkSize());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Vehicle getVehicleByOwner(int ownerId) {
        String sql = "SELECT * FROM Vehicles WHERE owner_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, ownerId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRowToVehicle(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateVehicle(Vehicle vehicle) {
        String sql = "UPDATE Vehicles SET make = ?, model = ?, color = ?, fuel_type = ?, plate = ?, total_seats = ?, trunk_size = ? WHERE owner_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vehicle.getMake());
            stmt.setString(2, vehicle.getModel());
            stmt.setString(3, vehicle.getColor());
            stmt.setString(4, vehicle.getFuelType());
            stmt.setString(5, vehicle.getPlate());
            stmt.setInt(6, vehicle.getTotalSeats());
            stmt.setString(7, vehicle.getTrunkSize());
            stmt.setInt(8, vehicle.getOwnerId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Vehicle mapRowToVehicle(ResultSet rs) throws SQLException {
        return new Vehicle(
            rs.getInt("vehicle_id"),
            rs.getInt("owner_id"),
            rs.getString("make"),
            rs.getString("model"),
            rs.getString("color"),
            rs.getString("fuel_type"),
            rs.getString("plate"),
            rs.getInt("total_seats"),
            rs.getString("trunk_size")
        );
    }
}
