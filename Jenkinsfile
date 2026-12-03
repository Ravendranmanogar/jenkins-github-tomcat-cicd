
pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        TOMCAT_URL = 'http://127.0.0.1:8080'
        APP_CONTEXT = '/sample'
        WAR_FILE = 'target/maven-web-application.war'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                sh 'mvn -B clean package'
            }
        }

        stage('Verify WAR') {
            steps {
                sh '''
                    test -f "$WAR_FILE"
                    ls -lh "$WAR_FILE"
                '''
            }
        }

        stage('Deploy to Tomcat') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'tomcat-deploy',
                        usernameVariable: 'TOMCAT_USER',
                        passwordVariable: 'TOMCAT_PASS'
                    )
                ]) {
                    sh '''
                        set +x

                        curl --fail --silent --show-error \
                          --user "$TOMCAT_USER:$TOMCAT_PASS" \
                          --upload-file "$WAR_FILE" \
                          "$TOMCAT_URL/manager/text/deploy?path=$APP_CONTEXT&update=true"
                    '''
                }
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                    curl --fail --silent --show-error \
                      "$TOMCAT_URL$APP_CONTEXT/"
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Application deployed to Tomcat!'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output.'
        }
    }
}