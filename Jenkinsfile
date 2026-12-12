pipeline {
    agent { label 'built-in' }
    options {
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }
    parameters {
        choice(name: 'ACTION', choices: ['PLAN', 'APPLY', 'DESTROY'],
               description: 'Terraform operation')
    }
    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
        TF_STATE = '/var/lib/jenkins/terraform-state/terraform-jenkins-lab/terraform.tfstate'
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Verify tools') {
            steps {
                sh 'terraform version; aws --version; aws sts get-caller-identity'
            }
        }
        stage('Init') {
            steps {
                sh 'terraform init -reconfigure -backend-config="path=$TF_STATE"'
            }
        }
        stage('Validate') {
            steps {
                sh 'terraform fmt -check'
                sh 'terraform validate'
            }
        }
        stage('Plan') {
            steps {
                script {
                    if (params.ACTION == 'DESTROY') {
                        sh 'terraform plan -destroy -out=execution.tfplan'
                    } else {
                        sh 'terraform plan -out=execution.tfplan'
                    }
                }
            }
        }
stage('Approval') {
            when { expression { params.ACTION != 'PLAN' } }
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    input message: "Approve Terraform ${params.ACTION}?", ok: 'Proceed'
                }
            }
        }
        stage('Apply or Destroy') {
            when { expression { params.ACTION != 'PLAN' } }
            steps { sh 'terraform apply -input=false execution.tfplan' }
        }
        stage('Outputs') {
            when { expression { params.ACTION == 'APPLY' } }
            steps { sh 'terraform output' }
        }
    }
    post {
        always { sh 'rm -f execution.tfplan' }
    }
}
