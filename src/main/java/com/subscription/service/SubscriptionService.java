package com.subscription.service;

import com.subscription.entity.Subscription;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.transaction.Transactional;
import jakarta.validation.Valid;
import jakarta.ws.rs.BadRequestException;
import java.time.LocalDateTime;
import java.util.List;

@ApplicationScoped
public class SubscriptionService {

    @Transactional
    public Subscription createSubscription(@Valid Subscription subscription) {
        // ULTRA-FAST path for 10k+ RPS - minimal validation only

        // Only essential date validation (fastest possible check)
        if (subscription.endDate.isBefore(subscription.startDate)) {
            throw new BadRequestException("Invalid dates");
        }

        // Direct persist - no existence checks for maximum speed
        // Rely on database constraints for data integrity
        subscription.persist();
        return subscription;
    }

    public List<Subscription> getAllSubscriptions() {
        return Subscription.listAll();
    }

    public Subscription getSubscriptionById(Long id) {
        return Subscription.findById(id);
    }

    public List<Subscription> getSubscriptionsByUserId(Long userId) {
        return Subscription.findByUserId(userId);
    }

    public List<Subscription> getSubscriptionsByCourseId(Long courseId) {
        return Subscription.findByCourseId(courseId);
    }

    public List<Subscription> getSubscriptionsByStatus(String status) {
        return Subscription.findByStatus(status);
    }

    public List<Subscription> getActiveSubscriptions() {
        return Subscription.findActiveSubscriptions();
    }

    public List<Subscription> getExpiredSubscriptions() {
        return Subscription.findExpiredSubscriptions();
    }

    @Transactional
    public Subscription updateSubscription(Long id, @Valid Subscription updatedSubscription) {
        Subscription subscription = Subscription.findById(id);
        if (subscription == null) {
            throw new BadRequestException("Not found");
        }

        if (updatedSubscription.endDate.isBefore(updatedSubscription.startDate)) {
            throw new BadRequestException("Invalid dates");
        }

        subscription.startDate = updatedSubscription.startDate;
        subscription.endDate = updatedSubscription.endDate;
        subscription.status = updatedSubscription.status;
        return subscription;
    }

    @Transactional
    public void deleteSubscription(Long id) {
        Subscription.deleteById(id);
    }

    public long getSubscriptionCount() {
        return Subscription.count();
    }

    @Transactional
    public void expireSubscriptions() {
        LocalDateTime now = LocalDateTime.now();
        Subscription.update("status = 'EXPIRED' where endDate < ?1 and status = 'ACTIVE'", now);
    }
}
