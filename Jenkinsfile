pipeline {
  agent any

  environment {
    NETLIFY_SITE_ID = '76e5336a-79e8-411c-a508-fba5bc294e50'
    NETLIFY_AUTH_TOKEN = credentials('netlify-token')
  }

  stages {
    stage('Build') {
      agent {
        docker {
          image 'node:18-alpine'
          reuseNode true
        }
      }
      steps {
          sh '''
            echo "Small change"
            ls -la
            node --version
            npm --version
            npm ci
            npm run build
            ls -la
          '''
      }
    }

    stage('Test') {
      parallel {
        stage('Unit Test') {
          agent {
            docker {
              image 'node:18-alpine'
              reuseNode true
            }
          }
          steps {
            echo 'Test stage'
            sh '''
              test -f build/index.html
              npm test
            '''
          }
          post {
            always {
              junit 'jest-results/junit.xml'
            }
          }
        }
        stage('E2E') {
          agent {
            docker {
              image 'mcr.microsoft.com/playwright:v1.39.0-jammy'
              reuseNode true
            }
          }
          steps {
            sh '''
              npm install serve
              node_modules/.bin/serve -s build &
              sleep 10
              npx playwright test --reporter=html
            '''
          }
          post {
            always {
              publishHTML([
                allowMissing: false,
                alwaysLinkToLastBuild: false,
                icon: '',
                keepAll: false,
                reportDir: 'playwright-report',
                reportFiles: 'index.html',
                reportName: 'Playwrite Local',
                reportTitles: '',
                useWrapperFileDirectly: true
              ])
            }
          }
        }
      }
    }

    stage('Deploy Staging') {
      agent {
        docker {
          image 'node:18-alpine'
          reuseNode true
        }
      }
      steps {
        sh '''
          npm install netlify-cli node-jq
          node_modules/.bin/netlify --version
          echo "Deploy to staging. Site ID: $NETLIFY_SITE_ID"
          node_modules/.bin/netlify status
          node_modules/.bin/netlify deploy --dir=build --json --no-build > deploy_output.json
        '''
        script {
          env.STAGING_URL = sh(script: "node_modules/.bin/node-jq -r '.deploy_url' deploy_output.json", returnStdout: true).trim()
        }
      }
    }

    stage('E2E Staging') {
      agent {
        docker {
          image 'mcr.microsoft.com/playwright:v1.39.0-jammy'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = "${env.STAGING_URL}"
      }
      steps {
        sh '''
          npm install serve
          node_modules/.bin/serve -s build &
          sleep 10
          npx playwright test --reporter=html
        '''
      }
      post {
        always {
          publishHTML([
            allowMissing: false,
            alwaysLinkToLastBuild: false,
            icon: '',
            keepAll: false,
            reportDir: 'playwright-report',
            reportFiles: 'index.html',
            reportName: 'Playwrite E2E Staging',
            reportTitles: '',
            useWrapperFileDirectly: true
          ])
        }
      }
    }

    stage('Approval') {
      steps {
        timeout(time: 15, unit: 'HOURS') {
          input message: 'Do you wish to deploy to production', ok: 'Yes, I am sure!'
        }
      }
    }

    stage('Deploy prod') {
      agent {
        docker {
          image 'node:18-alpine'
          reuseNode true
        }
      }
      steps {
        sh '''
          npm install netlify-cli
          node_modules/.bin/netlify --version
          echo "Deploy to production. Site ID: $NETLIFY_SITE_ID"
          node_modules/.bin/netlify status
          node_modules/.bin/netlify deploy --dir=build --prod --no-build
        '''
      }
    }

    stage('E2E Prod') {
      agent {
        docker {
          image 'mcr.microsoft.com/playwright:v1.39.0-jammy'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = 'https://wondrous-speculoos-0fd96c.netlify.app/'
      }
      steps {
        sh '''
          npm install serve
          node_modules/.bin/serve -s build &
          sleep 10
          npx playwright test --reporter=html
        '''
      }
      post {
        always {
          publishHTML([
            allowMissing: false,
            alwaysLinkToLastBuild: false,
            icon: '',
            keepAll: false,
            reportDir: 'playwright-report',
            reportFiles: 'index.html',
            reportName: 'Playwrite E2E Product',
            reportTitles: '',
            useWrapperFileDirectly: true
          ])
        }
      }
    }
  }
}
