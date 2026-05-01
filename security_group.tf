resource "aws_security_group" "linux_training" {
  name        = "linux-training-sg"
  description = "Security group for Linux training instances"

  # SSH access from allowed IPs
  dynamic "ingress" {
    for_each = var.allowed_ips
    content {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  # HTTP access from allowed IPs
  dynamic "ingress" {
    for_each = var.allowed_ips
    content {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  # HTTPS access from allowed IPs
  dynamic "ingress" {
    for_each = var.allowed_ips
    content {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "linux-training-sg"
  }
}
