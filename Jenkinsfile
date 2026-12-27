pipeline {
  agent any
  options { disableConcurrentBuilds() }
  triggers { githubPush() }

  stages {
    stage('Docker info') {
      steps { sh 'docker version && docker compose version' }
    }
    stage('Build') {
      steps {
        script { env.TAG = env.GIT_COMMIT.take(7) }
        sh 'rm -rf results && mkdir results'
        sh 'docker build -t portal:$TAG .'
      }
    }
    stage('Test with Docker') {
      steps {
        sh 'docker run --name test-docker-$BUILD_NUMBER portal:$TAG python -m pytest -v --junitxml=results/junit.xml'
      }
      post { always {
        sh 'docker cp test-docker-$BUILD_NUMBER:/app/results/junit.xml results/docker.xml || true'
        sh 'docker rm -f test-docker-$BUILD_NUMBER || true'
      } }
    }
    stage('Test with Compose') {
      steps {
        sh 'docker compose run --name test-compose-$BUILD_NUMBER test python -m pytest -v --junitxml=results/junit.xml'
      }
      post { always {
        sh 'docker cp test-compose-$BUILD_NUMBER:/app/results/junit.xml results/compose.xml || true'
        sh 'docker rm -f test-compose-$BUILD_NUMBER || true'
      } }
    }
    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
          sh '''
            echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
            docker tag portal:$TAG $DH_USER/submission-portal:$TAG
            docker push $DH_USER/submission-portal:$TAG
            docker logout
          '''
        }
      }
    }
    stage('Deploy') {
      steps { sh 'docker compose up -d --no-build portal' }
    }
    stage('Health check') {
      steps {
        sh 'docker compose up -d --no-build --wait --wait-timeout 60 portal'
        sh '''docker compose exec -T portal python -c "import urllib.request; print('HTTP', urllib.request.urlopen('http://127.0.0.1:5000/').status)"'''
      }
    }
  }

  post { always { junit allowEmptyResults: true, testResults: 'results/*.xml' } }
}