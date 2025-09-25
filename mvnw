pipeline {
  agent any
  options {
    buildDiscarder(logRotator(numToKeepStr: '5'))
  }
  stages {
    stage('Build') {
      steps {
        bat 'mvnw.cmd clean install site surefire-report:report'
        bat 'dir'
      }
    }
  }
  post {
    success {
      publishHTML([allowMissing: false,
        alwaysLinkToLastBuild: false,
        keepAll: false,
        reportDir: 'target/site',
        reportFiles: 'surefire-report.html',
        reportName: 'Surefire Report'])
    }
  }
}
