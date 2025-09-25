# Build stage
FROM mcr.microsoft.com/openjdk/jdk:11-windowsservercore-ltsc2019 AS build
WORKDIR /workspace/app

COPY mvnw.cmd .
COPY .mvn .mvn
COPY pom.xml .
COPY src src

# Run Maven Wrapper batch file
RUN mvnw.cmd install -DskipTests

# Extract dependencies
RUN mkdir target\dependency && powershell -Command "Expand-Archive -Path (Get-Item target\*.jar) -DestinationPath target\dependency"

# Runtime stage
FROM mcr.microsoft.com/openjdk/jdk:11-windowsservercore-ltsc2019
WORKDIR /app
VOLUME C:\\tmp
ARG DEPENDENCY=C:\\workspace\\app\\target\\dependency
COPY --from=build ${DEPENDENCY}\\BOOT-INF\\lib C:\\app\\lib
COPY --from=build ${DEPENDENCY}\\META-INF C:\\app\\META-INF
COPY --from=build ${DEPENDENCY}\\BOOT-INF\\classes C:\\app
ENTRYPOINT ["java","-Dserver.port=%PORT%","-cp","app;app/lib/*","com.example.demo.DemoApplication"]
