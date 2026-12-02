FROM docker.m.daocloud.io/library/eclipse-temurin:21-jre-jammy
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg
WORKDIR /app
COPY apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar /app/api.jar
ENTRYPOINT ["java", "-Xms64m", "-Xmx192m", "-XX:MaxMetaspaceSize=128m", "-jar", "/app/api.jar"]
