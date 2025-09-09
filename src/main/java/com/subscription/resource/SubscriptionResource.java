package com.subscription.resource;

import com.subscription.entity.Subscription;
import com.subscription.service.SubscriptionService;
import jakarta.inject.Inject;
import jakarta.validation.Valid;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.List;

@Path("/api/subscriptions")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class SubscriptionResource {

    @Inject
    SubscriptionService subscriptionService;

    @POST
    public Response createSubscription(@Valid Subscription subscription) {
        try {
            // Ultra-fast path for 10k+ RPS - no async validation overhead
            Subscription created = subscriptionService.createSubscription(subscription);
            return Response.status(Response.Status.CREATED).entity(created).build();
        } catch (BadRequestException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(new ErrorResponse(e.getMessage())).build();
        } catch (Exception e) {
            // Minimal error handling for maximum speed
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Error")).build();
        }
    }

    @GET
    public List<Subscription> getAllSubscriptions() {
        return subscriptionService.getAllSubscriptions();
    }

    @GET
    @Path("/{id}")
    public Subscription getSubscriptionById(@PathParam("id") Long id) {
        return subscriptionService.getSubscriptionById(id);
    }

    @GET
    @Path("/user/{userId}")
    public List<Subscription> getSubscriptionsByUserId(@PathParam("userId") Long userId) {
        return subscriptionService.getSubscriptionsByUserId(userId);
    }

    @GET
    @Path("/course/{courseId}")
    public List<Subscription> getSubscriptionsByCourseId(@PathParam("courseId") Long courseId) {
        return subscriptionService.getSubscriptionsByCourseId(courseId);
    }

    @GET
    @Path("/status/{status}")
    public List<Subscription> getSubscriptionsByStatus(@PathParam("status") String status) {
        return subscriptionService.getSubscriptionsByStatus(status);
    }

    @GET
    @Path("/active")
    public List<Subscription> getActiveSubscriptions() {
        return subscriptionService.getActiveSubscriptions();
    }

    @GET
    @Path("/expired")
    public List<Subscription> getExpiredSubscriptions() {
        return subscriptionService.getExpiredSubscriptions();
    }

    @PUT
    @Path("/{id}")
    public Response updateSubscription(@PathParam("id") Long id, @Valid Subscription subscription) {
        try {
            Subscription updated = subscriptionService.updateSubscription(id, subscription);
            return Response.ok(updated).build();
        } catch (BadRequestException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(new ErrorResponse(e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Error")).build();
        }
    }

    @DELETE
    @Path("/{id}")
    public Response deleteSubscription(@PathParam("id") Long id) {
        try {
            subscriptionService.deleteSubscription(id);
            return Response.noContent().build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Error")).build();
        }
    }

    @GET
    @Path("/count")
    public Response getSubscriptionCount() {
        try {
            return Response.ok(new CountResponse(subscriptionService.getSubscriptionCount())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Error")).build();
        }
    }

    @POST
    @Path("/expire")
    public Response expireSubscriptions() {
        try {
            subscriptionService.expireSubscriptions();
            return Response.ok(new MessageResponse("Updated")).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(new ErrorResponse("Error")).build();
        }
    }

    public static class ErrorResponse {
        public String error;
        public ErrorResponse(String error) { this.error = error; }
    }

    public static class CountResponse {
        public long count;
        public CountResponse(long count) { this.count = count; }
    }

    public static class MessageResponse {
        public String message;
        public MessageResponse(String message) { this.message = message; }
    }
}
