// Нужно: Docker на агенте, плагин Allure и credentials с ID opencart-admin
def run(String unixCmd, String winCmd = null) {
    if (isUnix()) { sh unixCmd } else { bat(winCmd ?: unixCmd) }
}

pipeline {
    agent any

    parameters {
        string(name: 'BASE_URL', defaultValue: 'http://host.docker.internal:8081', description: 'Адрес магазина, как его видит браузер')
        string(name: 'EXECUTOR', defaultValue: 'host.docker.internal', description: 'Хост Selenium (порт 4444)')
    }

    environment {
        IMAGE = 'opencart-tests'
        CONTAINER = "opencart-tests-${env.BUILD_NUMBER}"
    }

    stages {
        stage('Сборка образа') {
            steps {
                script { run "docker build -t ${env.IMAGE} ." }
            }
        }
        stage('Тесты') {
            steps {
                dir('allure-results') { deleteDir() }
                withCredentials([usernamePassword(credentialsId: 'opencart-admin',
                        usernameVariable: 'ADMIN_USER', passwordVariable: 'ADMIN_PASSWORD')]) {
                    script {
                        // Одинарные кавычки: пароль подставляет shell, а не Groovy
                        def start = 'docker run --name ' + env.CONTAINER +
                                ' --add-host=host.docker.internal:host-gateway ' + env.IMAGE
                        run(start + ' --base_url="$BASE_URL" --executor="$EXECUTOR" --admin_user="$ADMIN_USER" --admin_password="$ADMIN_PASSWORD"',
                            start + ' --base_url="%BASE_URL%" --executor="%EXECUTOR%" --admin_user="%ADMIN_USER%" --admin_password="%ADMIN_PASSWORD%"')
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                // отчёт забираем и после упавших тестов
                catchError(buildResult: null) { run "docker cp ${env.CONTAINER}:/app/allure-results/. allure-results" }
                catchError(buildResult: null) { run "docker rm -f ${env.CONTAINER}" }
            }
            allure results: [[path: 'allure-results']]
        }
    }
}
