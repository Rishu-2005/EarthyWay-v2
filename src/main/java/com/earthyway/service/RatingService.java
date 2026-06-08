package com.earthyway.service;

import com.earthyway.dao.RatingDao;
import com.earthyway.model.Rating;

import java.util.List;

public class RatingService {
    private final RatingDao ratingDao = new RatingDao();

    public boolean submitRating(int rideId, int raterId, int score, String comment) {
        if (score < 1 || score > 5) {
            return false;
        }
        Rating rating = new Rating(0, rideId, raterId, score, comment != null ? comment.trim() : "");
        return ratingDao.createRating(rating);
    }

    public Double getAverageRatingForUser(int userId) {
        return ratingDao.getAverageRatingForUser(userId);
    }

    public List<Rating> getRatingsForUser(int userId) {
        return ratingDao.getRatingsForUser(userId);
    }
}
