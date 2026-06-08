package com.earthyway.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Ride {
    private int rideId;
    private int driverId;
    private String driverName; // Helper for easy rendering
    private String driverPhone; // Helper
    private String source;
    private String destination;
    private LocalDateTime rideDate;
    private int seatsAvailable;
    private BigDecimal fare;

    // Coordinate & Route details added for OpenStreetMap search & mapping
    private double sourceLat;
    private double sourceLng;
    private double destLat;
    private double destLng;
    private String rideRules; // JSON or CSV format
    private double distanceKm;
    private String routePolyline;

    // Proximity search score and detour attributes
    private double distanceToPassengerSource;
    private double distanceToPassengerDest;
    private double detourKm;
    private double matchScore;

    public Ride() {}

    public Ride(int rideId, int driverId, String source, String destination, LocalDateTime rideDate, int seatsAvailable, BigDecimal fare) {
        this.rideId = rideId;
        this.driverId = driverId;
        this.source = source;
        this.destination = destination;
        this.rideDate = rideDate;
        this.seatsAvailable = seatsAvailable;
        this.fare = fare;
    }

    public Ride(int rideId, int driverId, String source, String destination, LocalDateTime rideDate, int seatsAvailable, BigDecimal fare,
                double sourceLat, double sourceLng, double destLat, double destLng, String rideRules, double distanceKm, String routePolyline) {
        this.rideId = rideId;
        this.driverId = driverId;
        this.source = source;
        this.destination = destination;
        this.rideDate = rideDate;
        this.seatsAvailable = seatsAvailable;
        this.fare = fare;
        this.sourceLat = sourceLat;
        this.sourceLng = sourceLng;
        this.destLat = destLat;
        this.destLng = destLng;
        this.rideRules = rideRules;
        this.distanceKm = distanceKm;
        this.routePolyline = routePolyline;
    }

    public int getRideId() {
        return rideId;
    }

    public void setRideId(int rideId) {
        this.rideId = rideId;
    }

    public int getDriverId() {
        return driverId;
    }

    public void setDriverId(int driverId) {
        this.driverId = driverId;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    public String getDriverPhone() {
        return driverPhone;
    }

    public void setDriverPhone(String driverPhone) {
        this.driverPhone = driverPhone;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public String getDestination() {
        return destination;
    }

    public void setDestination(String destination) {
        this.destination = destination;
    }

    public LocalDateTime getRideDate() {
        return rideDate;
    }

    public void setRideDate(LocalDateTime rideDate) {
        this.rideDate = rideDate;
    }

    public int getSeatsAvailable() {
        return seatsAvailable;
    }

    public void setSeatsAvailable(int seatsAvailable) {
        this.seatsAvailable = seatsAvailable;
    }

    public BigDecimal getFare() {
        return fare;
    }

    public void setFare(BigDecimal fare) {
        this.fare = fare;
    }

    public double getSourceLat() {
        return sourceLat;
    }

    public void setSourceLat(double sourceLat) {
        this.sourceLat = sourceLat;
    }

    public double getSourceLng() {
        return sourceLng;
    }

    public void setSourceLng(double sourceLng) {
        this.sourceLng = sourceLng;
    }

    public double getDestLat() {
        return destLat;
    }

    public void setDestLat(double destLat) {
        this.destLat = destLat;
    }

    public double getDestLng() {
        return destLng;
    }

    public void setDestLng(double destLng) {
        this.destLng = destLng;
    }

    public String getRideRules() {
        return rideRules;
    }

    public void setRideRules(String rideRules) {
        this.rideRules = rideRules;
    }

    public double getDistanceKm() {
        return distanceKm;
    }

    public void setDistanceKm(double distanceKm) {
        this.distanceKm = distanceKm;
    }

    public String getRoutePolyline() {
        return routePolyline;
    }

    public void setRoutePolyline(String routePolyline) {
        this.routePolyline = routePolyline;
    }

    // Search matches helper accessors
    public double getDistanceToPassengerSource() {
        return distanceToPassengerSource;
    }

    public void setDistanceToPassengerSource(double distanceToPassengerSource) {
        this.distanceToPassengerSource = distanceToPassengerSource;
    }

    public double getDistanceToPassengerDest() {
        return distanceToPassengerDest;
    }

    public void setDistanceToPassengerDest(double distanceToPassengerDest) {
        this.distanceToPassengerDest = distanceToPassengerDest;
    }

    public double getDetourKm() {
        return detourKm;
    }

    public void setDetourKm(double detourKm) {
        this.detourKm = detourKm;
    }

    public double getMatchScore() {
        return matchScore;
    }

    public void setMatchScore(double matchScore) {
        this.matchScore = matchScore;
    }

    /**
     * Check if a specific rule is active.
     */
    public boolean hasRule(String ruleName) {
        if (rideRules == null) return false;
        return rideRules.toLowerCase().contains(ruleName.toLowerCase());
    }
}
