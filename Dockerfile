# ── Stage 1: Build the Application JAR with pre-installed Maven ──
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Copy pom.xml and configure Google's Maven Central mirror (avoids HTTP 429 on Render)
COPY pom.xml ./
RUN mkdir -p /root/.m2 && printf '%s\n' \
    '<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">' \
    '  <mirrors>' \
    '    <mirror>' \
    '      <id>google-maven-central</id>' \
    '      <name>GCS Maven Central mirror</name>' \
    '      <url>https://maven-central.storage-download.googleapis.com/maven2/</url>' \
    '      <mirrorOf>central</mirrorOf>' \
    '    </mirror>' \
    '  </mirrors>' \
    '</settings>' > /root/.m2/settings.xml \
    && mvn dependency:resolve dependency:resolve-plugins -B

# Copy source code and webapp resources
COPY src ./src

# Package the application skipping tests (offline first, fallback to GCS mirror)
RUN mvn clean package -DskipTests -B -o || mvn clean package -DskipTests -B

# ── Stage 2: Minimal Production Runtime ──
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app

# Copy the built JAR from build stage
COPY --from=build /app/target/*.jar app.jar

# Copy webapp directory so embedded Tomcat finds physical JSP views
COPY src/main/webapp /app/src/main/webapp

# Expose port (Render injects $PORT dynamically)
EXPOSE 8081

# Optimize JVM memory for Render Free Tier (512MB RAM limit)
ENV JAVA_OPTS="-Xmx380m -Xms180m -XX:+UseG1GC"

# Run Spring Boot application
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
