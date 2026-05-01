variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 40
}

variable "ubuntu_version" {
  description = "Ubuntu version"
  type        = string
  default     = "24.04"
}

variable "allowed_ips" {
  description = "List of 3 IPs allowed to access SSH and web (80, 443)"
  type        = list(string)
  default     = [
    "203.0.113.0/32",      # IP 1 - Replace with actual IP
    "203.0.113.1/32",      # IP 2 - Replace with actual IP
    "203.0.113.2/32"       # IP 3 - Replace with actual IP
  ]

  validation {
    condition     = length(var.allowed_ips) == 3
    error_message = "Must provide exactly 3 IP addresses in CIDR format."
  }
}
