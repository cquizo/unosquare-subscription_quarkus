package com.subscription.service;

import com.subscription.entity.User;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.transaction.Transactional;
import jakarta.validation.Valid;
import jakarta.ws.rs.NotFoundException;
import java.util.List;

@ApplicationScoped
public class UserService {

    @Transactional
    public User createUser(@Valid User user) {
        // Check if email already exists
        User existingUser = User.findByEmail(user.email);
        if (existingUser != null) {
            throw new IllegalArgumentException("User with email " + user.email + " already exists");
        }
        user.persist();
        return user;
    }

    public List<User> getAllUsers() {
        return User.listAll();
    }

    public User getUserById(Long id) {
        User user = User.findById(id);
        if (user == null) {
            throw new NotFoundException("User with id " + id + " not found");
        }
        return user;
    }

    public User getUserByEmail(String email) {
        User user = User.findByEmail(email);
        if (user == null) {
            throw new NotFoundException("User with email " + email + " not found");
        }
        return user;
    }

    public List<User> getUsersByStatus(String status) {
        return User.findByStatus(status);
    }

    @Transactional
    public User updateUser(Long id, @Valid User updatedUser) {
        User user = getUserById(id);

        // Check if email is being changed and if it already exists
        if (!user.email.equals(updatedUser.email)) {
            User existingUser = User.findByEmail(updatedUser.email);
            if (existingUser != null) {
                throw new IllegalArgumentException("User with email " + updatedUser.email + " already exists");
            }
        }

        user.name = updatedUser.name;
        user.email = updatedUser.email;
        user.phone = updatedUser.phone;
        user.status = updatedUser.status;

        return user;
    }

    @Transactional
    public void deleteUser(Long id) {
        User user = getUserById(id);
        user.delete();
    }

    public long getUserCount() {
        return User.count();
    }

    public List<User> getActiveUsers() {
        return User.findActiveUsers();
    }
}
