package com.subscription.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.fasterxml.jackson.datatype.jsr310.deser.LocalDateTimeDeserializer;
import com.fasterxml.jackson.datatype.jsr310.ser.LocalDateTimeSerializer;
import io.quarkus.jackson.ObjectMapperCustomizer;
import jakarta.inject.Singleton;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Singleton
public class ObjectMapperConfig implements ObjectMapperCustomizer {

    @Override
    public void customize(ObjectMapper mapper) {
        JavaTimeModule javaTimeModule = new JavaTimeModule();

        // Custom deserializer that can handle timezone info by converting to LocalDateTime
        javaTimeModule.addDeserializer(LocalDateTime.class, new LocalDateTimeDeserializer(DateTimeFormatter.ISO_DATE_TIME) {
            @Override
            public LocalDateTime deserialize(com.fasterxml.jackson.core.JsonParser parser,
                                           com.fasterxml.jackson.databind.DeserializationContext context)
                                           throws java.io.IOException {
                String dateString = parser.getText();
                try {
                    // Try to parse as OffsetDateTime first, then convert to LocalDateTime
                    return java.time.OffsetDateTime.parse(dateString).toLocalDateTime();
                } catch (Exception e) {
                    try {
                        // Fall back to parsing as LocalDateTime directly
                        return LocalDateTime.parse(dateString, DateTimeFormatter.ISO_LOCAL_DATE_TIME);
                    } catch (Exception e2) {
                        // Last resort - try ISO_DATE_TIME
                        return LocalDateTime.parse(dateString, DateTimeFormatter.ISO_DATE_TIME);
                    }
                }
            }
        });

        javaTimeModule.addSerializer(LocalDateTime.class, new LocalDateTimeSerializer(DateTimeFormatter.ISO_LOCAL_DATE_TIME));

        mapper.registerModule(javaTimeModule);
        mapper.configure(com.fasterxml.jackson.databind.SerializationFeature.WRITE_DATES_AS_TIMESTAMPS, false);
        mapper.configure(com.fasterxml.jackson.databind.DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
    }
}
