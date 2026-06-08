package com.earthyway.service;

import com.earthyway.dao.UserDao;
import com.earthyway.dao.BookingDao;
import com.earthyway.dao.RideDao;
import com.earthyway.dao.VehicleDao;
import com.earthyway.dao.RatingDao;
import com.earthyway.model.User;
import com.earthyway.model.Booking;
import com.earthyway.model.Ride;
import com.earthyway.model.Vehicle;
import com.earthyway.util.PasswordHasher;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class UserService {
    private final UserDao userDao = new UserDao();
    private final BookingDao bookingDao = new BookingDao();
    private final RideDao rideDao = new RideDao();
    private final VehicleDao vehicleDao = new VehicleDao();
    private final RatingDao ratingDao = new RatingDao();

    public boolean register(String name, String email, String phone, String password, String role) {
        if (userDao.getUserByEmail(email) != null) {
            return false; // User already exists
        }
        String passwordHash = PasswordHasher.hashPassword(password);
        User user = new User(0, name, email, passwordHash, phone, role.toUpperCase(), null);
        return userDao.createUser(user);
    }

    public boolean registerWithVehicle(String name, String email, String phone, String password, String role, Vehicle vehicle) {
        if (userDao.getUserByEmail(email) != null) {
            return false;
        }
        String passwordHash = PasswordHasher.hashPassword(password);
        User user = new User(0, name, email, passwordHash, phone, role.toUpperCase(), null);
        boolean success = userDao.createUser(user);
        if (success && "DRIVER".equalsIgnoreCase(role)) {
            User registered = userDao.getUserByEmail(email);
            if (registered != null && vehicle != null) {
                vehicle.setOwnerId(registered.getUserId());
                return vehicleDao.createVehicle(vehicle);
            }
        }
        return success;
    }

    public User login(String email, String password) {
        User user = userDao.getUserByEmail(email);
        if (user != null && PasswordHasher.checkPassword(password, user.getPasswordHash())) {
            return user;
        }
        return null;
    }

    public User getUserById(int userId) {
        return userDao.getUserById(userId);
    }

    public List<User> getAllUsers() {
        return userDao.getAllUsers();
    }

    public boolean deleteUser(int userId) {
        return userDao.deleteUser(userId);
    }

    public boolean updateUserProfile(User user) {
        return userDao.updateUser(user);
    }

    public Vehicle getVehicleByOwner(int ownerId) {
        return vehicleDao.getVehicleByOwner(ownerId);
    }

    public boolean saveOrUpdateVehicle(Vehicle vehicle) {
        Vehicle existing = vehicleDao.getVehicleByOwner(vehicle.getOwnerId());
        if (existing != null) {
            return vehicleDao.updateVehicle(vehicle);
        } else {
            return vehicleDao.createVehicle(vehicle);
        }
    }

    // Dynamic Carbon and Money Savings Metrics
    public Map<String, Object> getUserStats(User user) {
        Map<String, Object> stats = new HashMap<>();
        
        // Dynamic Rating: live average or "New" if none exists
        Double liveRating = ratingDao.getAverageRatingForUser(user.getUserId());
        stats.put("ratingRaw", liveRating);
        stats.put("rating", liveRating != null ? String.format("%.1f", liveRating) : "New");

        if ("DRIVER".equalsIgnoreCase(user.getRole())) {
            List<Ride> rides = rideDao.getRidesByDriver(user.getUserId());
            int totalRides = rides.size();
            double totalEarned = 0.0;
            int totalSeatsShared = 0;
            double totalDistance = 0.0;
            
            for (Ride r : rides) {
                List<Booking> bookings = bookingDao.getBookingsByRide(r.getRideId());
                for (Booking b : bookings) {
                    if (b.isConfirmed()) {
                        totalSeatsShared += b.getSeatsBooked();
                        totalEarned += b.getSeatsBooked() * r.getFare().doubleValue();
                        totalDistance += r.getDistanceKm();
                    }
                }
            }
            
            // CO2 saved: 0.12 kg CO2 saved per km per shared passenger
            double co2Saved = totalSeatsShared * totalDistance * 0.12;
            int earthScore = (int)((totalRides * 10) + co2Saved + (totalSeatsShared * 5));
            
            stats.put("totalRides", totalRides);
            stats.put("totalEarned", totalEarned);
            stats.put("seatsShared", totalSeatsShared);
            stats.put("co2Saved", String.format("%.1f", co2Saved));
            stats.put("earthScore", earthScore);
            
        } else {
            List<Booking> bookings = bookingDao.getBookingsByPassenger(user.getUserId());
            int totalRidesTaken = 0;
            double totalSpent = 0.0;
            double totalDistance = 0.0;
            
            for (Booking b : bookings) {
                if (b.isConfirmed()) {
                    totalRidesTaken++;
                    totalSpent += b.getSeatsBooked() * b.getFare();
                    // Retrieve ride details for distance mapping
                    Ride r = rideDao.getRideById(b.getRideId());
                    if (r != null) {
                        totalDistance += r.getDistanceKm();
                    }
                }
            }
            
            // Passenger savings: 0.12 kg CO2 per shared km
            double co2Saved = totalDistance * 0.12;
            int earthScore = (int)((totalRidesTaken * 10) + co2Saved);
            
            stats.put("totalRides", totalRidesTaken);
            stats.put("totalSpent", totalSpent);
            stats.put("co2Saved", String.format("%.1f", co2Saved));
            stats.put("earthScore", earthScore);
        }
        
        return stats;
    }
}
