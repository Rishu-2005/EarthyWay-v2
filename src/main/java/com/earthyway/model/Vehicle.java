package com.earthyway.model;

public class Vehicle {
    private int vehicleId;
    private int ownerId;
    private String make;
    private String model;
    private String color;
    private String fuelType; // 'EV', 'HYBRID', 'PETROL', 'DIESEL'
    private String plate;
    private int totalSeats;
    private String trunkSize; // 'SMALL', 'MEDIUM', 'LARGE'

    public Vehicle() {}

    public Vehicle(int vehicleId, int ownerId, String make, String model, String color, String fuelType, String plate, int totalSeats, String trunkSize) {
        this.vehicleId = vehicleId;
        this.ownerId = ownerId;
        this.make = make;
        this.model = model;
        this.color = color;
        this.fuelType = fuelType;
        this.plate = plate;
        this.totalSeats = totalSeats;
        this.trunkSize = trunkSize;
    }

    public int getVehicleId() {
        return vehicleId;
    }

    public void setVehicleId(int vehicleId) {
        this.vehicleId = vehicleId;
    }

    public int getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(int ownerId) {
        this.ownerId = ownerId;
    }

    public String getMake() {
        return make;
    }

    public void setMake(String make) {
        this.make = make;
    }

    public String getModel() {
        return model;
    }

    public void setModel(String model) {
        this.model = model;
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }

    public String getFuelType() {
        return fuelType;
    }

    public void setFuelType(String fuelType) {
        this.fuelType = fuelType;
    }

    public String getPlate() {
        return plate;
    }

    public void setPlate(String plate) {
        this.plate = plate;
    }

    public int getTotalSeats() {
        return totalSeats;
    }

    public void setTotalSeats(int totalSeats) {
        this.totalSeats = totalSeats;
    }

    public String getTrunkSize() {
        return trunkSize;
    }

    public void setTrunkSize(String trunkSize) {
        this.trunkSize = trunkSize;
    }
}
