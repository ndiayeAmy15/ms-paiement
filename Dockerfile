# 1. Prend une image Java 21 légère comme base
FROM eclipse-temurin:21-jre-alpine

# 2. Définit le dossier de travail dans le conteneur
WORKDIR /app

# 3. Copie votre .jar (produit par Maven) dans le conteneur
COPY target/ms-paiement-0.0.1-SNAPSHOT.jar app.jar

# 4. Indique que l'application écoute sur le port 8080
EXPOSE 8080

# 5. Commande lancée au démarrage du conteneur
ENTRYPOINT ["java", "-jar", "app.jar"]