# Stage 1: Build Environment (Menggunakan JDK penuh untuk compile)
FROM maven:3.9.6-eclipse-temurin-21-alpine AS build
WORKDIR /app
COPY . .
RUN mvn clean package -DskipTests

# Stage 2: Production Runtime (Hanya menggunakan JRE minimal + OS Alpine super mini)
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Ambil file .jar yang sudah matang dari Stage 1
COPY --from=build /app/target/*.jar app.jar

# Tune-up JVM: Gunakan G1GC (sangat agresif mengembalikan memori idle ke OS)
ENV JAVA_TOOL_OPTIONS="-XX:+UseContainerSupport -XX:+UseG1GC -XX:MaxRAMPercentage=60.0 -Xss256k"

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]