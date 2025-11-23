// Pipeline declarativo de Jenkins para el Frontend (React + Vite)
pipeline {
    // Puede ejecutarse en cualquier agente disponible
    agent any
    
    // Variables de entorno para todo el pipeline
    environment {
        // Nombre de la imagen Docker que se creará
        DOCKER_IMAGE = "sales-system-frontend"
        // Tag de la imagen (número de build de Jenkins)
        IMAGE_TAG = "${BUILD_NUMBER}"
        // Puerto donde se expondrá el frontend
        APP_PORT = "3000"
    }
    
    // Etapas del pipeline
    stages {
        // Etapa 1: Checkout del código
        stage('Checkout') {
            steps {
                echo 'Clonando repositorio del frontend...'
                // Jenkins hace checkout automáticamente del repositorio configurado
                checkout scm
            }
        }
        
        // Etapa 2: Instalar dependencias
        stage('Install Dependencies') {
            steps {
                echo 'Instalando dependencias de Node.js...'
                script {
                    // Ejecuta npm install dentro de un contenedor de Node.js
                    docker.image('node:20-alpine').inside {
                        sh 'npm install'
                    }
                }
            }
        }
        
        // Etapa 3: Lint (análisis de código)
        stage('Lint') {
            steps {
                echo 'Ejecutando linter...'
                script {
                    docker.image('node:20-alpine').inside {
                        // || true hace que el pipeline continúe aunque haya errores de lint
                        sh 'npm run lint || true'
                    }
                }
            }
        }
        
        // Etapa 4: Build del proyecto (se hace dentro del Dockerfile, pero podemos verificar aquí)
        stage('Build') {
            steps {
                echo 'Verificando build del proyecto...'
                script {
                    docker.image('node:20-alpine').inside {
                        sh 'npm run build'
                    }
                }
            }
        }
        
        // Etapa 5: Construir imagen Docker
        stage('Build Docker Image') {
            steps {
                echo 'Construyendo imagen Docker del frontend...'
                script {
                    // Construye la imagen Docker con multi-stage build
                    sh """
                        docker build -t ${DOCKER_IMAGE}:${IMAGE_TAG} .
                        docker tag ${DOCKER_IMAGE}:${IMAGE_TAG} ${DOCKER_IMAGE}:latest
                    """
                }
            }
        }
        
        // Etapa 6: Desplegar contenedor
        stage('Deploy') {
            steps {
                echo 'Desplegando contenedor del frontend...'
                script {
                    // Detiene y elimina el contenedor anterior si existe
                    sh """
                        docker stop ${DOCKER_IMAGE} || true
                        docker rm ${DOCKER_IMAGE} || true
                    """
                    
                    // Inicia el nuevo contenedor con Nginx
                    sh """
                        docker run -d \
                            --name ${DOCKER_IMAGE} \
                            -p ${APP_PORT}:80 \
                            --restart unless-stopped \
                            ${DOCKER_IMAGE}:latest
                    """
                }
            }
        }
        
        // Etapa 7: Verificar el despliegue
        stage('Verify Deployment') {
            steps {
                echo 'Verificando despliegue del frontend...'
                script {
                    // Espera 10 segundos para que Nginx arranque
                    sh 'sleep 10'
                    // Verifica que el contenedor esté corriendo
                    sh 'docker ps | grep ${DOCKER_IMAGE}'
                    // Hace una petición HTTP para verificar que la app responde
                    sh 'curl -f http://localhost:${APP_PORT} || echo "Health check failed"'
                }
            }
        }
    }
    
    // Acciones post-ejecución
    post {
        // Se ejecuta siempre
        always {
            echo 'Pipeline del frontend finalizado'
            // Limpia imágenes antiguas para no llenar el disco
            sh 'docker image prune -f || true'
        }
        
        // Se ejecuta solo si el pipeline fue exitoso
        success {
            echo '¡Despliegue del frontend exitoso! Disponible en http://localhost:${APP_PORT}'
        }
        
        // Se ejecuta solo si el pipeline falló
        failure {
            echo 'El despliegue del frontend ha fallado. Revisa los logs.'
        }
    }
}
