# Stage 1: Build the JAR using Maven
FROM maven:3.9.6-eclipse-temurin-17-alpine AS builder

WORKDIR /build

# Pehle pom.xml copy karke dependencies cache karein (fast builds ke liye)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Ab source code copy karke JAR package banayein
COPY src ./src
RUN mvn clean package -DskipTests


# Stage 2: Minimal Runtime Image (Only JRE, no Maven/JDK/Source code)
FROM eclipse-temurin:17-jre-alpine

ENV APP_HOME=/usr/src/app
WORKDIR $APP_HOME

# Security ke liye non-root user banayein
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Sirf compiled JAR file ko Stage 1 se copy karein
COPY --from=builder /build/target/*.jar $APP_HOME/app.jar

# Ownership change karke non-root user switch karein
RUN chown -R appuser:appgroup $APP_HOME
USER appuser

EXPOSE 8080

# Container memory limit ke hisaab se JVM optimize karein
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
