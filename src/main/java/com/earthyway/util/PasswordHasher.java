package com.earthyway.util;

import org.mindrot.jbcrypt.BCrypt;

public class PasswordHasher {

    // Hashes a plain-text password using BCrypt
    public static String hashPassword(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Password cannot be empty");
        }
        return BCrypt.hashpw(password, BCrypt.gensalt(10));
    }

    // Verifies a plain-text password against a stored BCrypt hash
    public static boolean checkPassword(String password, String hashed) {
        if (password == null || hashed == null || password.isEmpty() || hashed.isEmpty()) {
            return false;
        }
        try {
            return BCrypt.checkpw(password, hashed);
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
