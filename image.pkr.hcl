packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.8"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "name_prefix" {
  type    = string
  default = "deadline-worker"
}

variable "aws_account_id" {
  type = string
}

variable "region_id" {
  type = string
  default = "us-east-1"
}

variable "iam_instance_profile" {
  type = string
  default = "PackerBuildRole"
}

source "amazon-ebs" "ubuntu" {
  ami_name             = "${var.name_prefix}-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  instance_type        = "c7i.large"
  region               = var.region_id
  ssh_username         = "ubuntu"
  iam_instance_profile = var.iam_instance_profile

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"]  # Canonical's AWS account ID
  }

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_size           = 150
    volume_type           = "gp3"
    delete_on_termination = true
  }
}

build {
  name = "${var.name_prefix}-build"

  sources = [
    "source.amazon-ebs.ubuntu"
  ]

  provisioner "shell" {
    script = "./update-system.sh"
  }

  provisioner "shell" {
    inline            = ["sudo reboot"]
    expect_disconnect = true
    pause_after       = "10s" # Optional, minimizes race condition risk
  }

  provisioner "shell" {
    script       = "./install-deadline.sh"
    max_retries  = 3
  }

  provisioner "shell" {
    script       = "./install-blender.sh"
    max_retries  = 3
  }
}
