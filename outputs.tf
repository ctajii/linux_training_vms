output "instance1_public_ip" {
  description = "Public IP of Linux Training Instance 1 (chris + brayden)"
  value       = aws_instance.linux_training_1.public_ip
}

output "instance1_private_ip" {
  description = "Private IP of Linux Training Instance 1"
  value       = aws_instance.linux_training_1.private_ip
}

output "instance2_public_ip" {
  description = "Public IP of Linux Training Instance 2 (chris + aric)"
  value       = aws_instance.linux_training_2.public_ip
}

output "instance2_private_ip" {
  description = "Private IP of Linux Training Instance 2"
  value       = aws_instance.linux_training_2.private_ip
}

output "ssh_commands" {
  description = "SSH commands to access the instances"
  value = {
    instance1_chris   = "ssh chris@${aws_instance.linux_training_1.public_ip}"
    instance1_brayden = "ssh brayden@${aws_instance.linux_training_1.public_ip}"
    instance2_chris   = "ssh chris@${aws_instance.linux_training_2.public_ip}"
    instance2_aric    = "ssh aric@${aws_instance.linux_training_2.public_ip}"
  }
}

output "web_addresses" {
  description = "Web server addresses (if Apache is running)"
  value = {
    instance1 = "http://${aws_instance.linux_training_1.public_ip}"
    instance2 = "http://${aws_instance.linux_training_2.public_ip}"
  }
}
