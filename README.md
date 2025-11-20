# Deadline Worker Render Node as Code - With Packer

A Packer-based infrastructure-as-code solution for building render node AMIs on AWS with Thinkbox Deadline Worker, Blender, and GPU support. This project automates the creation of Amazon Machine Images (AMIs) pre-configured with NVIDIA drivers, Deadline Worker for render farm integration, and Blender for 3D rendering workloads.

## Prerequisites

- AWS account with appropriate permissions (EC2, IAM, VPC)
- [Packer](https://developer.hashicorp.com/packer/install) (version >= 1.2.8)
- [Terraform](https://developer.hashicorp.com/terraform/install) or [Open Tofu](https://opentofu.org/) (version >= 1.0)
- AWS CLI configured with credentials
- SSH key pair in your AWS region

## Quick Start

### Step 1: Deploy IAM Roles with Terraform

Before building the AMI with Packer, deploy the required IAM roles and instance profile using Terraform:

```bash
cd aws-iam-role-deploy

# Initialize Terraform
terraform init

# Review the planned resources (optional)
terraform plan -var="name_prefix=deadline-worker" -var="aws_region=us-east-1"

# Deploy the IAM role and instance profile
terraform apply -var="name_prefix=deadline-worker" -var="aws_region=us-east-1"
```

After deployment, Terraform will output the `instance_profile_name`. Save this value as you'll need it for the Packer build.

**Output values:**
- `instance_profile_name`: The name of the IAM instance profile to use with Packer
- `instance_profile_arn`: The ARN of the instance profile
- `role_arn`: The ARN of the IAM role

### Step 2: Configure Deadline Worker Secrets

Before building the AMI, ensure your Deadline Worker SSL certificates and configuration are stored in AWS Secrets Manager:

```bash
# Store your Deadline Worker certificate
aws secretsmanager create-secret \
  --name deadline-worker-cert \
  --secret-string file://path/to/your/deadline.cer \
  --region us-east-1

# Store your Deadline Worker key
aws secretsmanager create-secret \
  --name deadline-worker-key \
  --secret-string file://path/to/your/deadline.key \
  --region us-east-1
```

The `get-secrets.sh` script will automatically retrieve these during EC2 initialization.

### Step 3: Build the AMI with Packer

Return to the project root directory and run the Packer build:

```bash
cd ..

packer build \
  -var "aws_account_id=<YOUR_AWS_ACCOUNT_ID>" \
  -var "region_id=us-east-1" \
  -var "name_prefix=deadline-worker" \
  -var "iam_instance_profile=<INSTANCE_PROFILE_NAME_FROM_TERRAFORM>" \
  image.pkr.hcl
```

**Variables explained:**

- `aws_account_id`: Your AWS account ID (12-digit number)
- `region_id`: AWS region for AMI creation (default: us-east-1)
- `name_prefix`: Prefix for the AMI name (default: deadline-worker)
- `iam_instance_profile`: Name of the IAM instance profile created by Terraform

The build process will:

1. Launch an EC2 instance based on Ubuntu 24.04 LTS
2. Update the system packages
3. Install NVIDIA drivers and GPU utilities
4. Install Deadline Worker dependencies
5. Install Blender for rendering
6. Configure automatic secret retrieval for Deadline Worker SSL certificates
7. Shut down the instance and create the final AMI

**Build time**: Approximately 20-30 minutes

## Instance Configuration

The Packer build creates instances with the following specifications:

- **Instance Type**: g4dn.xlarge or similar GPU-enabled instance (verify GPU availability in your region)
- **Base AMI**: Ubuntu 24.04 LTS (Canonical official image)
- **Root Volume**: 150 GB gp3 EBS volume
- **SSH Username**: ubuntu
- **GPU Support**: NVIDIA drivers and CUDA toolkit
- **Rendering Engines**: Blender with CUDA support

## Build Process and Scripts

The AMI build process uses the following provisioning scripts executed in order:

1. **update-system.sh** - Updates system packages and base dependencies
2. **install-nvidia-drivers.sh** - Installs NVIDIA GPU drivers and CUDA toolkit
3. **install-software.sh** - Installs base software dependencies
4. **install-deadline.sh** - Installs Thinkbox Deadline Worker and configures dependencies
5. **install-blender.sh** - Installs Blender with CUDA support for GPU rendering
6. **ec2-user-data.sh** - EC2 user data script for runtime configuration

> **Note:** Scripts execute in order, and some scripts depend on installations from previous steps.

## Extending Functionality with Custom Scripts

You can easily extend the render node image by adding custom installation scripts. The build process is defined in `image.pkr.hcl` and follows a specific sequence.

### Adding Custom Rendering Software

1. **Create a new shell script** in the project root directory (e.g., `install-custom-renderer.sh`):

```bash
#!/bin/bash
set -e

echo "Installing custom rendering software..."

# Update package manager
sudo apt-get update

# Install your rendering software
# Example: Install V-Ray

echo "Custom software installation completed."
```

2. **Make the script executable**:

```bash
chmod +x install-custom-renderer.sh
```

3. **Add a provisioner to `image.pkr.hcl`** in the `build` block. Insert it in the appropriate sequence (typically after `install-blender.sh`):

```hcl
provisioner "shell" {
  script       = "./install-custom-renderer.sh"
  max_retries  = 3
}
```

## Troubleshooting

### Build fails with "permission denied"

Ensure your IAM user/role has the required permissions:

- EC2 instance launch and termination
- AMI creation
- Security group management
- VPC/subnet access
- Secrets Manager read access

### Packer can't find the IAM instance profile

Verify the instance profile name is correct by running:

```bash
aws iam list-instance-profiles
```

### NVIDIA driver installation fails

The NVIDIA driver installation can be sensitive to kernel versions. Check:

- If you've performed a kernel update, ensure you've rebooted to load the latest kernel
- Verify the Nouveau driver is not running
- If using AWS-provided drivers, ensure the S3 bucket is readable from EC2

### Deadline Worker fails to connect

Check the following:

- Secrets Manager secrets exist and contain valid SSL certificates
- IAM instance profile has Secrets Manager read permissions
- Deadline Repository server is reachable from the render node

### Build timeout errors

If the build includes explicit pause times, you may need to adjust them:

- Increase `pause_before` values in provisioners
- Check AWS API rate limits
- Verify internet connectivity during build


## Security Considerations

- The IAM instance profile includes S3 read access for NVIDIA and DCV buckets
- Update the S3 bucket policies if using custom license or driver buckets
- Restrict security group ingress to only necessary ports
- Consider using AWS Systems Manager Session Manager instead of SSH for access
- Regularly update base AMI and dependencies (this tool can help you automate updates)

## Additional Resources

- [Packer Documentation](https://developer.hashicorp.com/packer/docs)
- [AWS EC2 GPU Instances](https://aws.amazon.com/ec2/instance-types/#Accelerated_Computing)
- [Thinkbox Deadline Documentation](https://docs.thinkboxsoftware.com/products/deadline/latest/1_User%20Manual/index.html)
- [Blender GPU Rendering](https://docs.blender.org/manual/en/latest/render/cycles/gpu_rendering.html)


## License

MIT License. This project is provided as-is for infrastructure automation purposes. **Always verify before deploying code into your environment**.