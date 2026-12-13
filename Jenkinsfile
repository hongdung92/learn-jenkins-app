pipeline {
  agent any

  environment {
    NETLIFY_SITE_ID = '6d3b0b2e-d9c8-4202-98c2-8ccefee49c67'
    NETLIFY_AUTH_TOKEN = credentials('netlify-token_v2')
    REACT_APP_VERSION = "1.0.$BUILD_ID"
  }

  stages {
    stage('AWS') {
      agent {
        docker {
          image 'amazon/aws-cli'
          args "--entrypoint=''"
        }
      }
      environment {
        AWS_S3_BUCKET = 'my-jenkins202612'
      }
      steps {
        withCredentials([usernamePassword(credentialsId: 'my-aws', passwordVariable: 'AWS_SECRET_ACCESS_KEY', usernameVariable: 'AWS_ACCESS_KEY_ID')]) {
          sh '''
            aws --version
            echo "Hello S3" >> index.html
            aws s3 cp index.html s3://$AWS_S3_BUCKET/index.html
          '''
        }
      }
    }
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
              image 'my-playwright'
              reuseNode true
            }
          }
          steps {
            sh '''
              serve -s build &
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
          image 'my-playwright'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = 'STAGING_URL_TO_BE_SET'
      }
      steps {
        sh '''
          netlify --version
          echo "Deploy to staging. Site ID: $NETLIFY_SITE_ID"
          netlify status
          netlify deploy --dir=build --json --no-build > deploy_output.json
          CI_ENVIRONMENT_URL=$(node-jq -r '.deploy_url' deploy_output.json)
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
          image 'my-playwright'
          reuseNode true
        }
      }
      environment {
        CI_ENVIRONMENT_URL = 'https://sensational-croissant-fcc2ab.netlify.app/'
      }
      steps {
        sh '''
          node --version
          netlify --version
          echo "Deploy to production. Site ID: $NETLIFY_SITE_ID"
          netlify status
          netlify deploy --dir=build --prod --no-build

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
