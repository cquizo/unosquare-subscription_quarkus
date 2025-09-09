FROM openjdk:21-jdk-slim

ENV LANGUAGE='en_US:en'

# Install curl for health checks
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

# Copy the uber jar
COPY target/subscription-quarkus-1.0.0-SNAPSHOT-runner.jar /deployments/app.jar

EXPOSE 8080

ENV JAVA_OPTS="-Dquarkus.http.host=0.0.0.0 -Djava.util.logging.manager=org.jboss.logmanager.LogManager"

ENTRYPOINT ["java", "-jar", "/deployments/app.jar"]
