package com.earthyway.dao;

import com.earthyway.model.Rating;
import com.earthyway.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class RatingDao {

    public boolean createRating(Rating rating) {
        String sql = "INSERT INTO Ratings (ride_id, rater_id, score, comment) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, rating.getRideId());
            stmt.setInt(2, rating.getRaterId());
            stmt.setInt(3, rating.getScore());
            stmt.setString(4, rating.getComment());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Double getAverageRatingForUser(int userId) {
        // A user's rating can be passenger rating or driver rating. Let's calculate the live average.
        // We'll look up ratings for rides where the user was the driver OR the passenger.
        // If the user has no ratings, return null (so we show "New").
        String sql = "SELECT AVG(r.score) as avg_score FROM Ratings r " +
                     "JOIN Rides rd ON r.ride_id = rd.ride_id " +
                     "WHERE rd.driver_id = ? OR r.rater_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    double val = rs.getDouble("avg_score");
                    if (rs.wasNull()) {
                        return null;
                    }
                    return val;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Rating> getRatingsForUser(int userId) {
        List<Rating> list = new ArrayList<>();
        String sql = "SELECT r.*, u.name as rater_name FROM Ratings r " +
                     "JOIN Users u ON r.rater_id = u.user_id " +
                     "JOIN Rides rd ON r.ride_id = rd.ride_id " +
                     "WHERE rd.driver_id = ? ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Rating rating = new Rating(
                        rs.getInt("rating_id"),
                        rs.getInt("ride_id"),
                        rs.getInt("rater_id"),
                        rs.getInt("score"),
                        rs.getString("comment")
                    );
                    rating.setRaterName(rs.getString("rater_name"));
                    list.add(rating);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
