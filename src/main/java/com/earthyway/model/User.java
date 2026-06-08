package com.earthyway.model;

public class User {
    private int userId;
    private String name;
    private String email;
    private String passwordHash;
    private String phone;
    private String role; // 'DRIVER', 'PASSENGER', 'ADMIN'
    private String avatarPath;

    public User() {}

    public User(int userId, String name, String email, String passwordHash, String phone, String role) {
        this.userId = userId;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.phone = phone;
        this.role = role;
    }

    public User(int userId, String name, String email, String passwordHash, String phone, String role, String avatarPath) {
        this.userId = userId;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.phone = phone;
        this.role = role;
        this.avatarPath = avatarPath;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getAvatarPath() {
        return avatarPath;
    }

    public void setAvatarPath(String avatarPath) {
        this.avatarPath = avatarPath;
    }
    
    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(this.role);
    }

    public boolean isDriver() {
        return "DRIVER".equalsIgnoreCase(this.role);
    }

    public boolean isPassenger() {
        return "PASSENGER".equalsIgnoreCase(this.role);
    }

    /**
     * Helper to render neutral initials avatar when photo is empty.
     */
    public String getInitials() {
        if (name == null || name.trim().isEmpty()) {
            return "EW";
        }
        String[] parts = name.trim().split("\\s+");
        if (parts.length >= 2) {
            return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
        }
        return name.substring(0, Math.min(2, name.length())).toUpperCase();
    }
}
