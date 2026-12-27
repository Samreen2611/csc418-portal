pipeline {
  agent any
  triggers { githubPush() }
  stages {
    stage('Docker info') {
      steps { sh 'docker version && docker compose version' }
    }
  }
}