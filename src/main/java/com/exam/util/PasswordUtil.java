package com.exam.util;

import org.mindrot.jbcrypt.BCrypt;

public class PasswordUtil {
    
    /**
     * Hashes a plain-text password using BCrypt.
     * @param password Plain-text password
     * @return BCrypt-hashed password
     */
    public static String hashPassword(String password) {
        if (password == null || password.trim().isEmpty()) {
            throw new IllegalArgumentException("Password cannot be empty");
        }
        return BCrypt.hashpw(password, BCrypt.gensalt(10));
    }

    /**
     * Checks if a plain-text password matches a hashed password.
     * @param password Plain-text password
     * @param hashed BCrypt-hashed password to check against
     * @return true if matches, false otherwise
     */
    public static boolean checkPassword(String password, String hashed) {
        if (password == null || hashed == null) {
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
