package com.subscription.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntity;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "subscriptions", indexes = {
    @Index(name = "idx_user_course_status", columnList = "user_id, course_id, status"),
    @Index(name = "idx_user_id", columnList = "user_id"),
    @Index(name = "idx_course_id", columnList = "course_id"),
    @Index(name = "idx_status", columnList = "status"),
    @Index(name = "idx_end_date", columnList = "end_date")
})
public class Subscription extends PanacheEntity {

    @NotNull(message = "User ID is required")
    @Column(name = "user_id", nullable = false)
    public Long userId;

    @NotNull(message = "Course ID is required")
    @Column(name = "course_id", nullable = false)
    public Long courseId;

    @NotNull(message = "Start date is required")
    @Column(name = "start_date", nullable = false)
    public LocalDateTime startDate;

    @NotNull(message = "End date is required")
    @Column(name = "end_date", nullable = false)
    public LocalDateTime endDate;

    @NotNull(message = "Status is required")
    @Size(max = 50, message = "Status must not exceed 50 characters")
    @Column(name = "status", nullable = false, length = 50)
    public String status;

    @Column(name = "created_at", nullable = false)
    public LocalDateTime createdAt;

    @Column(name = "updated_at")
    public LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // Finder methods
    public static List<Subscription> findByUserId(Long userId) {
        return find("userId", userId).list();
    }

    public static List<Subscription> findByCourseId(Long courseId) {
        return find("courseId", courseId).list();
    }

    public static List<Subscription> findByStatus(String status) {
        return find("status", status).list();
    }

    public static List<Subscription> findActiveSubscriptions() {
        return find("status", "ACTIVE").list();
    }

    public static List<Subscription> findExpiredSubscriptions() {
        return find("endDate < ?1", LocalDateTime.now()).list();
    }

    public static Subscription findByUserAndCourse(Long userId, Long courseId) {
        return find("userId = ?1 and courseId = ?2", userId, courseId).firstResult();
    }
}
