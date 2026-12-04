pipeline {
  agent any

  environment {
    NETLIFY_SITE_ID = '6d3b0b2e-d9c8-4202-98c2-8ccefee49c67'
    NETLIFY_AUTH_TOKEN = credentials('netlify-token_v2')
    REACT_APP_VERSION = "1.0.$BUILD_ID"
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
              image 'mcr.microsoft.com/playwright:v1.64.1-noble'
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
          image 'mcr.microsoft.com/playwright:v1.64.1-noble'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = 'STAGING_URL_TO_BE_SET'
      }
      steps {
        sh '''
          npm install netlify-cli node-jq
          node_modules/.bin/netlify --version
          echo "Deploy to staging. Site ID: $NETLIFY_SITE_ID"
          node_modules/.bin/netlify status
          node_modules/.bin/netlify deploy --dir=build --json --no-build > deploy_output.json
          CI_ENVIRONMENT_URL=$(node_modules/.bin/node-jq -r '.deploy_url' deploy_output.json)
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
          image 'mcr.microsoft.com/playwright:v1.64.1-noble'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = 'https://sensational-croissant-fcc2ab.netlify.app/'
      }
      steps {
        sh '''
          node --version
          npm install netlify-cli
          node_modules/.bin/netlify --version
          echo "Deploy to production. Site ID: $NETLIFY_SITE_ID"
          node_modules/.bin/netlify status
          node_modules/.bin/netlify deploy --dir=build --prod --no-build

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
