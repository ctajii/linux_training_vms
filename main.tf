data "aws_ami" "ubuntu_24" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# User data script for instance 1 (chris + brayden)
data "template_file" "user_data_instance1" {
  template = file("${path.module}/user_data_instance1.sh")
}

# User data script for instance 2 (chris + aric)
data "template_file" "user_data_instance2" {
  template = file("${path.module}/user_data_instance2.sh")
}

# EC2 Instance 1 - Chris and Brayden
resource "aws_instance" "linux_training_1" {
  ami                    = data.aws_ami.ubuntu_24.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.linux_training.id]
  user_data              = data.template_file.user_data_instance1.rendered

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    delete_on_termination = true
  }

  tags = {
    Name = "linux-training-1-chris-brayden"
  }
}

# EC2 Instance 2 - Chris and Aric
resource "aws_instance" "linux_training_2" {
  ami                    = data.aws_ami.ubuntu_24.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.linux_training.id]
  user_data              = data.template_file.user_data_instance2.rendered

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    delete_on_termination = true
  }

  tags = {
    Name = "linux-training-2-chris-aric"
  }
}
