pipeline {
    agent any

    environment {
        DOCKERHUB_CREDENTIALS = credentials('dockerhub-credentials') // configure in Jenkins
        DOCKER_IMAGE = "abhinayrimil/weather-app"
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/abhinayrimilpurty/weather-app-go.git'
            }
        }

        stage('Build Go App') {
            steps {
                sh '''
                go mod tidy
                go build -o weather-app main.go
                '''
            }
        }

        stage('Test') {
            steps {
                sh '''
                go test ./...
                '''
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                docker build -t $DOCKER_IMAGE:$BUILD_NUMBER .
                '''
            }
        }

        stage('Docker Push') {
            steps {
                script {
                    docker.withRegistry('https://index.docker.io/v1/', DOCKERHUB_CREDENTIALS) {
                        sh "docker push $DOCKER_IMAGE:$BUILD_NUMBER"
                        sh "docker tag $DOCKER_IMAGE:$BUILD_NUMBER $DOCKER_IMAGE:latest"
                        sh "docker push $DOCKER_IMAGE:latest"
                    }
                }
            }
        }

        stage('Security Scan') {
            steps {
                sh '''
                trivy image $DOCKER_IMAGE:$BUILD_NUMBER || true
                '''
            }
        }
    }

    post {
        success {
            echo "✅ Build & Push successful!"
        }
        failure {
            echo "❌ Build failed!"
        }
    }
}
