// Trusted Linux lab agent with Node 24, Docker Compose v2, curl and OpenSSL.
pipeline {
  agent { label 'aidis-lab' }
  options {
    skipDefaultCheckout(true)
    disableConcurrentBuilds()
    timeout(time: 30, unit: 'MINUTES')
  }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Dependencies') { steps { sh 'npm ci' } }
    stage('Validate') { steps { sh 'npm run lint && npm run typecheck && npm run format:check' } }
    stage('Unit tests') { steps { sh 'npm test' } }
    stage('Local build') { steps { sh 'npm run build' } }
    stage('Container and database smoke test') { steps { sh 'sh scripts/check-lab.sh' } }
  }
}
