package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.User;
import com.hideyoshi.course.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserService {

    private final UserRepository userRepository;

    /**
     * Create a new user
     */
    public User createUser(User user) {
        user.setCreatedAt(Instant.now());
        user.setEmailVerified(false); // Default to unverified
        return userRepository.save(user);
    }

    /**
     * Get user by ID
     */
    @Transactional(readOnly = true)
    public Optional<User> getUserById(String id) {
        return userRepository.findById(id);
    }

    /**
     * Get user by username
     */
    @Transactional(readOnly = true)
    public Optional<User> getUserByUsername(String username) {
        return userRepository.findAll().stream()
                .filter(user -> username.equals(user.getUsername()))
                .findFirst();
    }

    /**
     * Get user by email
     */
    @Transactional(readOnly = true)
    public Optional<User> getUserByEmail(String email) {
        return userRepository.findAll().stream()
                .filter(user -> email.equals(user.getEmail()))
                .findFirst();
    }

    /**
     * Get all users
     */
    @Transactional(readOnly = true)
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    /**
     * Get all users with pagination
     */
    @Transactional(readOnly = true)
    public Page<User> getAllUsersPaginated(Pageable pageable) {
        return userRepository.findAll(pageable);
    }

    /**
     * Update user
     */
    public User updateUser(String id, User userDetails) {
        return userRepository.findById(id)
                .map(existingUser -> {
                    existingUser.setUsername(userDetails.getUsername());
                    existingUser.setEmail(userDetails.getEmail());
                    existingUser.setCountry(userDetails.getCountry());
                    existingUser.setEmailVerified(userDetails.isEmailVerified());
                    return userRepository.save(existingUser);
                })
                .orElseThrow(() -> new RuntimeException("User not found with id: " + id));
    }

    /**
     * Update user password
     */
    public User updateUserPassword(String id, String newPassword) {
        return userRepository.findById(id)
                .map(existingUser -> {
                    existingUser.setPassword(newPassword);
                    return userRepository.save(existingUser);
                })
                .orElseThrow(() -> new RuntimeException("User not found with id: " + id));
    }

    /**
     * Verify user email
     */
    public User verifyUserEmail(String id) {
        return userRepository.findById(id)
                .map(existingUser -> {
                    existingUser.setEmailVerified(true);
                    return userRepository.save(existingUser);
                })
                .orElseThrow(() -> new RuntimeException("User not found with id: " + id));
    }

    /**
     * Delete user
     */
    public void deleteUser(String id) {
        if (userRepository.existsById(id)) {
            userRepository.deleteById(id);
        } else {
            throw new RuntimeException("User not found with id: " + id);
        }
    }

    /**
     * Check if user exists
     */
    @Transactional(readOnly = true)
    public boolean userExists(String id) {
        return userRepository.existsById(id);
    }

    /**
     * Check if username exists
     */
    @Transactional(readOnly = true)
    public boolean usernameExists(String username) {
        return userRepository.findAll().stream()
                .anyMatch(user -> username.equals(user.getUsername()));
    }

    /**
     * Check if email exists
     */
    @Transactional(readOnly = true)
    public boolean emailExists(String email) {
        return userRepository.findAll().stream()
                .anyMatch(user -> email.equals(user.getEmail()));
    }

    /**
     * Get users by country
     */
    @Transactional(readOnly = true)
    public List<User> getUsersByCountry(String country) {
        return userRepository.findAll().stream()
                .filter(user -> country.equalsIgnoreCase(user.getCountry()))
                .toList();
    }

    /**
     * Get verified users only
     */
    @Transactional(readOnly = true)
    public List<User> getVerifiedUsers() {
        return userRepository.findAll().stream()
                .filter(User::isEmailVerified)
                .toList();
    }

    /**
     * Search users by username or email
     */
    @Transactional(readOnly = true)
    public List<User> searchUsers(String searchTerm) {
        return userRepository.findAll().stream()
                .filter(user -> user.getUsername().toLowerCase().contains(searchTerm.toLowerCase()) ||
                        user.getEmail().toLowerCase().contains(searchTerm.toLowerCase()))
                .toList();
    }

    /**
     * Authenticate user
     */
    @Transactional(readOnly = true)
    public Optional<User> authenticateUser(String username, String password) {
        return getUserByUsername(username)
                .filter(user -> password.equals(user.getPassword()));
    }
}





