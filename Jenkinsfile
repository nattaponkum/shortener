// ไปป์ไลน์ CI ของแอปลิงก์สั้น (declarative pipeline) — โครงตั้งต้นของ lab บทที่ 5
// ไฟล์นี้ผ่าน declarative linter แล้ว รันได้ทันที แต่แต่ละ stage ยังแค่พิมพ์ข้อความ
// เติมงานตามคอมเมนต์ที่มีหมายเลขทีละข้อ แล้ว commit + สั่ง build ดูผลใน Jenkins ทุกครั้ง
pipeline {
    agent any

    options {
        skipDefaultCheckout()  // ดึงโค้ดเองใน stage Checkout
        timeout(time: 15, unit: 'MINUTES')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    environment {
        IMAGE_NAME = 'shortener'
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    def scmVars = checkout scm
                    env.GIT_SHORT = scmVars.GIT_COMMIT.substring(0, 7)
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}-${env.GIT_SHORT}"
                    echo "ดึงโค้ด commit ${scmVars.GIT_COMMIT} แล้ว"
                }
            }
        }

        stage('Lint') {
            agent {
                docker {
                    image 'python:3.12-slim'
                    reuseNode true
                }
            }
            steps {
                sh '''
                    python3 -m venv .venv
                    .venv/bin/pip install -q --no-cache-dir --disable-pip-version-check -r requirements-dev.txt
                    .venv/bin/ruff check .
                    .venv/bin/ruff format --check .
                '''
            }
        }

        stage('Test') {
            agent {
                docker {
                    image 'python:3.12-slim'
                    reuseNode true
                }
            }
            steps {
                sh 'rm -rf reports && .venv/bin/pytest --junitxml=reports/junit.xml --cov-report=xml:reports/coverage.xml'
            }
            post {
                always {
                    junit 'reports/junit.xml'
                    archiveArtifacts artifacts: 'reports/coverage.xml', allowEmptyArchive: true
                }
            }
        }

        stage('Build Image') {
            steps {
                // TODO 9: docker build แล้วติด tag ${IMAGE_NAME}:${IMAGE_TAG}
                echo "จะ build image ${IMAGE_NAME}:${IMAGE_TAG}"
            }
        }
    }

    post {
        always {
            echo "จบ build #${env.BUILD_NUMBER}"
        }
        // TODO 10: เพิ่ม success และ failure ให้พิมพ์ข้อความแจ้งผลที่บอกได้ว่าได้ image อะไร หรือต้องไปดูตรงไหน
    }
}
