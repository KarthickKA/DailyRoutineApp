FROM eclipse-temurin:21-jre

WORKDIR /app
COPY target/focusforge-api-*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]

