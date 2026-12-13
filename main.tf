# ==========================================
# SECURITY GROUP
# ==========================================

resource "aws_security_group" "web_sg" {
  name        = "terraform-jenkins-web-sg"
  description = "Allow HTTP traffic"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-Jenkins-SG"
  }
}

# ==========================================
# EC2 INSTANCE
# ==========================================

resource "aws_instance" "web" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web_sg.id]

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  user_data = <<-SCRIPT
    #!/bin/bash
    set -e
    dnf install -y nginx
    systemctl enable --now nginx
    echo '<h1>Terraform + Jenkins: EC2 Created Successfully</h1>' > /usr/share/nginx/html/index.html
  SCRIPT

  tags = {
    Name        = var.instance_name
    Environment = "Development"
  }
}

# ==========================================
# S3 BUCKET
# ==========================================

resource "aws_s3_bucket" "demo" {
  bucket = var.bucket_name

  tags = {
    Name = "Terraform-Jenkins-S3"
  }
}

# ==========================================
# S3 PUBLIC ACCESS BLOCK
# ==========================================

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
