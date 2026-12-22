# Étape 1 : Build de l'application (Maven + JDK)
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Étape 2 : Image d'exécution légère (JRE uniquement)
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Bonnes pratiques sécurité : ne jamais tourner en root
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

## Etape 3 : PostgreSQl 
FROM postgres:15.20-alpine3.24 as postgres

ARG POSTGRES_USER
ARG POSTGRES_PASSWORD
ARG POSTGRES_DB
# Définir les variables d'environnement pour le mot de passe et l'utilisateur
ENV POSTGRES_USER=${POSTGRES_USER}
ENV POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
ENV POSTGRES_DB=${POSTGRES_DB}

# Exposer le port PostgreSQL
EXPOSE 5432