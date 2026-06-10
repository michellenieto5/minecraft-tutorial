variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu Server 24.04 LTS AMI ID (region-specific)"
  type        = string
  default     = "ami-0e86e20dae9224db8" # Ubuntu 24.04 LTS in us-east-1
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "public_key_path" {
  description = "Path to your SSH public key file (e.g. ~/.ssh/minecraftKey.pub)"
  type        = string
  default     = "~/.ssh/minecraftKey.pub"
}
