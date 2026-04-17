terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_security_group" "app_sg" {
  name        = "${var.app_name}-sg"
  description = "Allow HTTP and SSH"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# r5.large = 2 vCPU, 16 GB RAM
resource "aws_instance" "app_server" {
  ami                    = var.ami_id
  instance_type          = "r5.large" # 16 GB RAM
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y python3 python3-pip
    pip3 install flask==3.0.3
    mkdir -p /app
    cat > /app/app.py << 'PYEOF'
    from flask import Flask, jsonify
    app = Flask(__name__)

    @app.route("/")
    def home():
        return jsonify({"status": "ok", "message": "Hello from Python App!"})

    @app.route("/health")
    def health():
        return jsonify({"status": "healthy"})

    if __name__ == "__main__":
        app.run(host="0.0.0.0", port=5000)
    PYEOF
    python3 /app/app.py &
  EOF

  tags = {
    Name        = var.app_name
    Environment = var.environment
  }
}
