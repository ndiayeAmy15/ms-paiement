pipeline {
    agent none
    stages {

        stage('Build Maven') {
            agent {
                docker {
                    //lance un conteneur MAven+Java pour ce stage
                    image 'maven:3.9.6-eclipse-temurin-21'

                    // -u root = exécute en tant que root
                    // ↑ -v = monte le cache Maven local dans le conteneur
                    //        évite de re-télécharger les dépendances à chaque build
                    args '-u root -v $HOME/.m2:/root/.m2'
                }
            }
            steps {
                sh "mvn clean package -DskipTests"
            }
        }

        stage('Unit Test') {
            agent{
                docker {
                    image 'maven:3.9.6-eclipse-temurin-21'
                    args '-u root -v $HOME/.m2:/root/.m2'
                }
            }
            steps {
                sh "mvn Test"
            }
        }

        stage('Push to Docker Hub') {
            agent{
                docker {
                    image 'docker:25.0.3'
                    // ↑ utilise une image Docker (pour faire du Docker)

                    args '-u root -v /var/run/docker.sock:/var/run/docker.sock'
                    // ↑ monte le socket Docker du serveur Jenkins
                    //   permet au conteneur de parler au Docker du serveur hôte
                }
            }

            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub_credentials'
                    passwordVariable: 'DOCKER_HUB_PASSWORD'
                    usernameVariable: 'DOCKER_HUB_USERNAME'
                )]) {
                    // ↑ connexion à Docker Hub
                    sh  "docker login -u $DOCKER_HUB_USERNAME -p $DOCKER_HUB_PASSWORD"

                    // ↑ construit l'image Docker
                    // ↑ $BUILD_NUMBER = numéro auto du build Jenkins (1, 2, 3...)
                     sh "docker build -t ndiayeamy/evalspringsecu:v$BUILD_NUMBER ."
                     sh "docker push ndiayeamy/evalspringsecu:v$BUILD_NUMBER"

                }
            }
        }

        stage('Deploy on Remote Server') {
            agent any
            steps  {
                script {
                            def userInput = input(
                                message: 'Voulez-vous déployer sur le serveur distant ?',
                                ok: 'Déployer'
                                // ↑ Jenkins affiche un bouton "Déployer"
                                // ↑ le pipeline se met en pause et attend votre clic
                                // ↑ comme "when: manual" dans GitLab CI
                            )
                            if (userInput != null) {
                                // ↑ si vous avez cliqué "Déployer"
                                sh """
                                                    ssh -i /idrsa -o StrictHostKeyChecking=no user@remote.server.com '
                                                                // ↑ connexion SSH au serveur distant
                                                                // ↑ -i /idrsa = clé privée SSH montée comme volume
                                                                // ↑ StrictHostKeyChecking=no = pas de vérification d'hôte

                                                                cd /home/user/app &&
                                                                // ↑ va dans le dossier de l'application

                                                                docker pull ngorseck/evalspringsecu:v$BUILD_NUMBER &&
                                                                // ↑ télécharge la nouvelle image depuis Docker Hub

                                                                docker stop evalspringsecu || true &&
                                                                // ↑ arrête l'ancien conteneur (|| true = pas d'erreur s'il n'existe pas)

                                                                docker rm evalspringsecu || true &&
                                                                // ↑ supprime l'ancien conteneur

                                                                docker run -d --name evalspringsecu -p 8080:8080 \
                                                                ngorseck/evalspringsecu:v$BUILD_NUMBER
                                                                // ↑ lance le nouveau conteneur sur le port 8080
                                                                '
                                                """
                            }
                        }

            }
        }
    }
    post{
        success {
                echo "Pipeline build successfully"
                // ↑ affiché si TOUS les stages passent ✅
            }
            failure {
                echo "Pipeline failed si"
                // ↑ affiché si UN stage échoue ❌
            }
    }
}