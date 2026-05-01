# Linux Training AWS Infrastructure

This Terraform configuration creates 2 AWS EC2 instances for Linux training purposes.

## Instances

### Instance 1 (chris + brayden)
- **Users**: chris, brayden
- **Passwords**: Set in `user_data_instance1.sh` before deploying (replace `CHANGEME_*` placeholders)
- **Features**: SSH password auth enabled, Apache installed but disabled

### Instance 2 (chris + aric)
- **Users**: chris, aric
- **Passwords**: Set in `user_data_instance2.sh` before deploying (replace `CHANGEME_*` placeholders)
- **Features**: SSH password auth enabled, Apache installed but disabled

## Instance Specifications

- **Instance Type**: t3.small (2 vCPU, 2GB memory)
- **OS**: Ubuntu 24.04 LTS
- **Root Volume**: 40GB gp3
- **Region**: us-east-1 (configurable via `aws_region` variable)

## SSH Access

Once deployed, you can SSH into the instances using passwords:

```bash
# Instance 1
ssh chris@<INSTANCE1_IP>
ssh brayden@<INSTANCE1_IP>

# Instance 2
ssh chris@<INSTANCE2_IP>
ssh aric@<INSTANCE2_IP>
```

## Apache Webserver

Apache is installed but intentionally **disabled and stopped** on both instances. This is a learning exercise:
- Users need to start the Apache service
- A basic welcome page is created at `/var/www/html/index.html`
- Commands to fix:
  ```bash
  sudo systemctl enable apache2
  sudo systemctl start apache2
  ```

## Deployment

1. **Set passwords** — copy the example scripts and fill in real passwords:
   ```bash
   cp user_data_instance1.sh.example user_data_instance1.sh
   cp user_data_instance2.sh.example user_data_instance2.sh
   # Edit both files and replace the CHANGEME_* placeholders
   ```
   The actual `.sh` files are gitignored so passwords stay off git.

2. **Copy and configure tfvars**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars and set your allowed_ips
   ```

3. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply
   ```

4. **Get instance IPs**:
   ```bash
   terraform output
   ```

## Cleanup

To destroy all resources:
```bash
terraform destroy
```

## Notes

- SSH password authentication is enabled for ease of training
- chris has sudo privileges on both servers
- Passwords are for training purposes only - use proper SSH keys in production
- Security group allows SSH (port 22), HTTP (80), and HTTPS (443) from anywhere
