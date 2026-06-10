#!/bin/bash
set -e

echo "=========================================="
echo " Minecraft AWS Deployment - Setup Script"
echo "=========================================="

# --- Step 1: Generate SSH key if it doesn't exist ---
if [ ! -f ~/.ssh/minecraftKey ]; then
  echo "[1/4] Generating SSH key pair..."
  ssh-keygen -t rsa -b 4096 -f ~/.ssh/minecraftKey -N ""
  echo "      SSH key created at ~/.ssh/minecraftKey"
else
  echo "[1/4] SSH key already exists at ~/.ssh/minecraftKey, skipping."
fi

# --- Step 2: Terraform provision ---
echo "[2/4] Running Terraform to provision AWS resources..."
cd terraform
terraform init
terraform apply -auto-approve
MINECRAFT_IP=$(terraform output -raw instance_public_ip)
echo "      EC2 instance public IP: $MINECRAFT_IP"
cd ..

# --- Step 3: Update Ansible inventory with the real IP ---
echo "[3/4] Updating Ansible inventory with instance IP..."
sed -i '' "s/MINECRAFT_IP/$MINECRAFT_IP/" ansible/inventory.ini

# --- Step 4: Wait for SSH to be available, then run Ansible ---
echo "[4/4] Waiting for SSH to become available on $MINECRAFT_IP..."
until ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -i ~/.ssh/minecraftKey ubuntu@$MINECRAFT_IP echo "SSH ready" 2>/dev/null; do
  echo "      Still waiting..."
  sleep 10
done

echo "      Running Ansible playbook..."
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml

echo ""
echo "=========================================="
echo " Deployment complete!"
echo " Minecraft server IP: $MINECRAFT_IP"
echo " Verify with: nmap -sV -Pn -p T:25565 $MINECRAFT_IP"
echo "=========================================="
