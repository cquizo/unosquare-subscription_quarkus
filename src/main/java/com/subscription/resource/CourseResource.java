package com.subscription.resource;

import com.subscription.entity.Course;
import com.subscription.service.CourseService;
import jakarta.inject.Inject;
import jakarta.validation.Valid;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.math.BigDecimal;
import java.util.List;

@Path("/api/courses")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class CourseResource {

    @Inject
    CourseService courseService;

    @POST
    public Response createCourse(@Valid Course course) {
        try {
            Course created = courseService.createCourse(course);
            return Response.status(Response.Status.CREATED).entity(created).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Failed to create course")).build();
        }
    }

    @GET
    public List<Course> getAllCourses() {
        return courseService.getAllCourses();
    }

    @GET
    @Path("/{id}")
    public Course getCourseById(@PathParam("id") Long id) {
        return courseService.getCourseById(id);
    }

    @GET
    @Path("/status/{status}")
    public List<Course> getCoursesByStatus(@PathParam("status") String status) {
        return courseService.getCoursesByStatus(status);
    }

    @GET
    @Path("/active")
    public List<Course> getActiveCourses() {
        return courseService.getActiveCourses();
    }

    @GET
    @Path("/category/{category}")
    public List<Course> getCoursesByCategory(@PathParam("category") String category) {
        return courseService.getCoursesByCategory(category);
    }

    @GET
    @Path("/price")
    public List<Course> getCoursesByPriceRange(@QueryParam("min") BigDecimal minPrice,
                                              @QueryParam("max") BigDecimal maxPrice) {
        return courseService.getCoursesByPriceRange(minPrice, maxPrice);
    }

    @PUT
    @Path("/{id}")
    public Response updateCourse(@PathParam("id") Long id, @Valid Course course) {
        try {
            Course updated = courseService.updateCourse(id, course);
            return Response.ok(updated).build();
        } catch (NotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(new ErrorResponse(e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Failed to update course")).build();
        }
    }

    @DELETE
    @Path("/{id}")
    public Response deleteCourse(@PathParam("id") Long id) {
        try {
            courseService.deleteCourse(id);
            return Response.noContent().build();
        } catch (NotFoundException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(new ErrorResponse(e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Failed to delete course")).build();
        }
    }

    @GET
    @Path("/count")
    public Response getCourseCount() {
        return Response.ok(new CountResponse(courseService.getCourseCount())).build();
    }

    public static class ErrorResponse {
        public String error;

        public ErrorResponse(String error) {
            this.error = error;
        }
    }

    public static class CountResponse {
        public long count;

        public CountResponse(long count) {
            this.count = count;
        }
    }
}
