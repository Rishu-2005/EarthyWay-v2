package com.earthyway.service;

import com.earthyway.dao.RideDao;
import com.earthyway.dao.VehicleDao;
import com.earthyway.model.Ride;
import com.earthyway.model.Vehicle;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public class RideService {
    private final RideDao rideDao = new RideDao();
    private final VehicleDao vehicleDao = new VehicleDao();
    private final GeocodeService geocodeService = new GeocodeService();

    public boolean publishRide(int driverId, String source, String destination, LocalDateTime rideDate, int seatsAvailable, double fare) {
        if (source == null || source.trim().isEmpty() || destination == null || destination.trim().isEmpty() || seatsAvailable <= 0 || fare < 0) {
            return false;
        }
        
        // 1. Validation: Drivers cannot publish a ride without a vehicle on file
        Vehicle v = vehicleDao.getVehicleByOwner(driverId);
        if (v == null) {
            System.err.println("Driver ID " + driverId + " does not have a vehicle registered!");
            return false;
        }

        // 2. Geocode endpoints and compute metrics
        double[] src = geocodeService.geocode(source);
        double[] dst = geocodeService.geocode(destination);
        double distance = calculateHaversine(src[0], src[1], dst[0], dst[1]);

        Ride ride = new Ride(0, driverId, source.trim(), destination.trim(), rideDate, seatsAvailable, BigDecimal.valueOf(fare),
                             src[0], src[1], dst[0], dst[1], "[\"No Smoking\"]", distance, null);
        return rideDao.createRide(ride);
    }

    public boolean publishRideWithDetails(int driverId, String source, String destination, LocalDateTime rideDate, int seatsAvailable, double fare,
                                          double srcLat, double srcLng, double dstLat, double dstLng, String rules, double distanceKm, String polyline) {
        if (source == null || source.trim().isEmpty() || destination == null || destination.trim().isEmpty() || seatsAvailable <= 0 || fare < 0) {
            return false;
        }

        // Validation: Driver must have a vehicle
        Vehicle v = vehicleDao.getVehicleByOwner(driverId);
        if (v == null) {
            return false;
        }

        // Ensure lat/lng are correct or fallback if zero passed
        if (srcLat == 0.0 || srcLng == 0.0) {
            double[] src = geocodeService.geocode(source);
            srcLat = src[0];
            srcLng = src[1];
        }
        if (dstLat == 0.0 || dstLng == 0.0) {
            double[] dst = geocodeService.geocode(destination);
            dstLat = dst[0];
            dstLng = dst[1];
        }
        if (distanceKm <= 0.0) {
            distanceKm = calculateHaversine(srcLat, srcLng, dstLat, dstLng);
        }

        Ride ride = new Ride(0, driverId, source.trim(), destination.trim(), rideDate, seatsAvailable, BigDecimal.valueOf(fare),
                             srcLat, srcLng, dstLat, dstLng, rules, distanceKm, polyline);
        return rideDao.createRide(ride);
    }

    public List<Ride> searchRides(String source, String destination, String dateStr) {
        // Automatically upgrades text-based search to Coordinate-Based Proximity Search (25 km radius)
        if (source != null && !source.trim().isEmpty() && destination != null && !destination.trim().isEmpty()) {
            double[] src = geocodeService.geocode(source);
            double[] dst = geocodeService.geocode(destination);
            
            // If coordinates resolved successfully, run proximity search
            if (src[0] != 0.0 && dst[0] != 0.0) {
                return rideDao.searchRidesProximity(src[0], src[1], dst[0], dst[1], dateStr, 25.0);
            }
        }
        // Fallback to text matching
        return rideDao.searchRides(source, destination, dateStr);
    }

    public List<Ride> searchRidesProximity(double srcLat, double srcLng, double dstLat, double dstLng, String dateStr, double radiusKm) {
        return rideDao.searchRidesProximity(srcLat, srcLng, dstLat, dstLng, dateStr, radiusKm);
    }

    public Ride getRideById(int rideId) {
        Ride ride = rideDao.getRideById(rideId);
        if (ride != null) {
            if (ride.getSourceLat() == 0.0 || ride.getSourceLng() == 0.0 || 
                ride.getDestLat() == 0.0 || ride.getDestLng() == 0.0) {
                System.out.println("[Geocode Backfill] Fetching missing coordinates for Ride ID: " + rideId);
                double[] src = geocodeService.geocode(ride.getSource());
                double[] dst = geocodeService.geocode(ride.getDestination());
                if (src != null && src[0] != 0.0) {
                    ride.setSourceLat(src[0]);
                    ride.setSourceLng(src[1]);
                }
                if (dst != null && dst[0] != 0.0) {
                    ride.setDestLat(dst[0]);
                    ride.setDestLng(dst[1]);
                }
                if (ride.getDistanceKm() <= 0.0) {
                    ride.setDistanceKm(calculateHaversine(ride.getSourceLat(), ride.getSourceLng(), ride.getDestLat(), ride.getDestLng()));
                }
                rideDao.updateRideCoordinates(ride);
            }
        }
        return ride;
    }

    public List<Ride> getAllRides() {
        return rideDao.getAllRides();
    }

    public List<Ride> getRidesByDriver(int driverId) {
        return rideDao.getRidesByDriver(driverId);
    }

    public boolean deleteRide(int rideId) {
        return rideDao.deleteRide(rideId);
    }

    private double calculateHaversine(double lat1, double lon1, double lat2, double lon2) {
        double R = 6371; // Earth radius in km
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                   Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                   Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }
}
