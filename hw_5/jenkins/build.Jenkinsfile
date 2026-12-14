pipeline {
    agent any

    tools {
        jdk 'jdk17'
    }

    options {
        skipDefaultCheckout()
    }

    environment {
        JAVA_HOME = "/opt/jdk17"
        PATH = "/opt/jdk17/bin:/opt/maven/bin:${env.PATH}"
        NEXUS_URL = "nexus:8081"
        NEXUS_CREDENTIALS_ID = "nexus_cred"
        VERSION = "1.0.${BUILD_NUMBER}"
    }

    stages {

        stage('Environment Check') {
            steps {
                sh """
                    echo "Java version:"
                    java -version
                    echo "Maven version:"
                    mvn -version
                    echo "Current directory:"
                    pwd
                    echo "JAVA_HOME: ${JAVA_HOME}"
                """
            }
        }

        stage('git clone') {
            steps {
                git branch: "${REPO_BRANCH}", url: "${REPO_URL}"
            }
        }

        stage('Build') {
            steps {
                dir('hw_5/app') {
                    sh 'mvn -B clean package -DskipTests'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                dir('hw_5/app') {
                    withSonarQubeEnv('sonarqube') {
                        sh 'mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar -Dsonar.projectKey=health-app -Dsonar.projectName=health-app'
                    }
                }
            }
        }

        stage('Run test') {
            steps {
                dir('hw_5/app') {
                    sh 'mvn -B test'
                }
            }
        }

        stage('Generate Allure report') {
            steps {
                allure includeProperties: false, results: [[path: 'hw_5/app/target/allure-results']]
            }
        }

        stage('Deploy to Nexus') {
            steps {
                nexusArtifactUploader(
                    nexusVersion: 'nexus3',
                    protocol: 'http',
                    nexusUrl: "${NEXUS_URL}",
                    credentialsId: "${NEXUS_CREDENTIALS_ID}",
                    repository: 'maven-releases',
                    groupId: 'com.example',
                    version: "${VERSION}",
                    artifacts: [
                        [artifactId: 'health-app', classifier: '', file: 'hw_5/app/target/app.jar', type: 'jar']
                    ]
                )
            }
        }

        stage('Run Job') {
            steps {
                build job: 'deploy', parameters: [string(name: 'VERSION', value: "${VERSION}")]
            }
        }
    }
}
