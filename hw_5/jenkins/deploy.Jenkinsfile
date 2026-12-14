pipeline {
    agent any

    options {
        skipDefaultCheckout()
    }

    parameters {
        string(name: 'VERSION', defaultValue: '', description: 'Версия приложения в Nexus, например 1.0.1')
    }

    environment {
        NEXUS_URL = "http://nexus:8081"
        NEXUS_CREDENTIALS_ID = "nexus_cred"
    }

    stages {

        stage('Download from Nexus') {
            steps {
                withCredentials([usernamePassword(credentialsId: "${NEXUS_CREDENTIALS_ID}", usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASS')]) {
                    sh '''
                        if [ -z "$VERSION" ]; then
                            echo "Ошибка: не задана версия приложения VERSION"
                            exit 1
                        fi
                        curl -f -u "$NEXUS_USER:$NEXUS_PASS" -o app.jar "$NEXUS_URL/repository/maven-releases/com/example/health-app/$VERSION/health-app-$VERSION.jar"
                        ls -l app.jar
                    '''
                }
            }
        }

        stage('Git clone ansible') {
            steps {
                dir('repo') {
                    git branch: "${REPO_BRANCH}", url: "${REPO_URL}"
                }
            }
        }

        stage('Run ansible') {
            steps {
                dir('repo/hw_5/ansible') {
                    sh "ansible-playbook site.yml -e app_jar=${WORKSPACE}/app.jar"
                }
            }
        }
    }
}
