// ไปป์ไลน์ CI/CD ของแอปลิงก์สั้น (declarative pipeline) — โครงตั้งต้นของ lab บทที่ 6
// ส่วน CI (Checkout → Lint → Test → Build Image) ยกมาจาก solution ของบทที่ 5 ทำงานได้จริงแล้ว
// ส่วน CD (Push → Deploy Staging → Smoke Test → Deploy Production) ยังแค่พิมพ์ข้อความ เติม TODO ทีละข้อ
// ไฟล์นี้ผ่าน declarative linter แล้ว: commit แล้วกด "Scan Multibranch Pipeline Now" ที่ job shortener ได้ทันที
pipeline {
    agent any

    options {
        timeout(time: 30, unit: 'MINUTES')             // รวมเวลารออนุมัติด้วย
        buildDiscarder(logRotator(numToKeepStr: '20'))
        disableConcurrentBuilds()
        skipDefaultCheckout()
    }

    environment {
        IMAGE_NAME = 'shortener'
        REGISTRY = 'localhost:18500'          // registry ในเครื่อง (service registry ใน jenkins/compose.yaml)
        APP_HOST = 'host.docker.internal'     // smoke test เรียกแอปบนเครื่องผ่านชื่อนี้ (Jenkins อยู่ใน container)
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    def scmVars = checkout scm
                    env.GIT_SHORT = scmVars.GIT_COMMIT.substring(0, 7)
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}-${env.GIT_SHORT}"
                    // รุ่นของแอปจากไฟล์ VERSION (trim ตัด newline ท้ายไฟล์ออก) ใช้ต่อใน Build Image และ Smoke Test
                    env.APP_VERSION = readFile('VERSION').trim()
                }
                echo "branch ${env.BRANCH_NAME}: จะ build รุ่น ${APP_VERSION} เป็น image ${IMAGE_NAME}:${IMAGE_TAG}"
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
                    python -m venv .venv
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
                // TODO 5: ส่งรุ่นของแอปเข้า docker build --build-arg APP_VERSION=${APP_VERSION}
                sh 'docker build -q --build-arg APP_VERSION=${APP_VERSION} -t ${IMAGE_NAME}:${IMAGE_TAG} .'
            }
        }

        stage('Push') {
            steps {
                // TODO 6: docker tag ${IMAGE_NAME}:${IMAGE_TAG} เป็น ${REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG} แล้ว docker push
                sh '''
                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}
                    docker push ${REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}
                '''
            }
        }

        stage('Deploy Staging') {
            // TODO 8: ให้ stage นี้ทำเฉพาะ branch main (when { branch 'main' })
            //         แล้วเรียก bash scripts/deploy.sh ${IMAGE_TAG} staging
            steps {
                echo 'TODO: deploy ขึ้น staging'
            }
        }

        stage('Smoke Test') {
            // TODO 10: เฉพาะ branch main เรียก bash scripts/smoke.sh staging ${APP_VERSION}
            steps {
                echo 'TODO: smoke test บน staging'
            }
        }

        stage('Deploy Production') {
            // TODO 11: (1) when { beforeInput true; branch 'main' }
            //          (2) input { message '...'; ok 'อนุมัติ'; id 'ApproveProd' } ให้คนกดอนุมัติก่อน
            //          (3) deploy ขึ้น prod แล้ว smoke test prod ด้วยรุ่น ${APP_VERSION}
            steps {
                echo 'TODO: รออนุมัติแล้ว deploy ขึ้น production'
            }
        }
    }

    post {
        success {
            echo "สำเร็จ: image ${env.IMAGE_TAG} ผ่าน pipeline แล้ว"
        }
        failure {
            echo "ล้มเหลว: build #${BUILD_NUMBER} ไม่ผ่าน ดูว่า stage ไหนเป็นสีแดงแล้วเปิด log ของ stage นั้น"
        }
        always {
            echo "จบ build #${BUILD_NUMBER} ใช้เวลา ${currentBuild.durationString}"
        }
    }
}
