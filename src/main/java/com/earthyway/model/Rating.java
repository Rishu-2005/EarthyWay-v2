package com.earthyway.model;

public class Rating {
    private int ratingId;
    private int rideId;
    private int raterId;
    private String raterName; // Helper
    private int score;
    private String comment;

    public Rating() {}

    public Rating(int ratingId, int rideId, int raterId, int score, String comment) {
        this.ratingId = ratingId;
        this.rideId = rideId;
        this.raterId = raterId;
        this.score = score;
        this.comment = comment;
    }

    public int getRatingId() {
        return ratingId;
    }

    public void setRatingId(int ratingId) {
        this.ratingId = ratingId;
    }

    public int getRideId() {
        return rideId;
    }

    public void setRideId(int rideId) {
        this.rideId = rideId;
    }

    public int getRaterId() {
        return raterId;
    }

    public void setRaterId(int raterId) {
        this.raterId = raterId;
    }

    public String getRaterName() {
        return raterName;
    }

    public void setRaterName(String raterName) {
        this.raterName = raterName;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) {
        this.comment = comment;
    }
}
