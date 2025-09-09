package com.subscription.service;

import com.subscription.entity.Course;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.transaction.Transactional;
import jakarta.validation.Valid;
import jakarta.ws.rs.NotFoundException;
import java.math.BigDecimal;
import java.util.List;

@ApplicationScoped
public class CourseService {

    @Transactional
    public Course createCourse(@Valid Course course) {
        course.persist();
        return course;
    }

    public List<Course> getAllCourses() {
        return Course.listAll();
    }

    public Course getCourseById(Long id) {
        Course course = Course.findById(id);
        if (course == null) {
            throw new NotFoundException("Course with id " + id + " not found");
        }
        return course;
    }

    public List<Course> getCoursesByStatus(String status) {
        return Course.findByStatus(status);
    }

    public List<Course> getActiveCourses() {
        return Course.findActiveCourses();
    }

    public List<Course> getCoursesByCategory(String category) {
        return Course.findByCategory(category);
    }

    public List<Course> getCoursesByPriceRange(BigDecimal minPrice, BigDecimal maxPrice) {
        return Course.findByPriceRange(minPrice, maxPrice);
    }

    @Transactional
    public Course updateCourse(Long id, @Valid Course updatedCourse) {
        Course course = getCourseById(id);

        course.name = updatedCourse.name;
        course.description = updatedCourse.description;
        course.price = updatedCourse.price;
        course.durationDays = updatedCourse.durationDays;
        course.status = updatedCourse.status;
        course.category = updatedCourse.category;

        return course;
    }

    @Transactional
    public void deleteCourse(Long id) {
        Course course = getCourseById(id);
        course.delete();
    }

    public long getCourseCount() {
        return Course.count();
    }
}
