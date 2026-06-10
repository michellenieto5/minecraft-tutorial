# Minecraft Server Deployment on AWS (Automated)

This project automates the full configuration of a Minecraft Java Edition server on AWS EC2, using **Terraform** for AWS resources and **Ansible** for server configuration. No manual steps in the AWS Console are required.

---

## Background
### What will we do?

We are deploying a Minecraft Java Edition server on an AWS EC2 instance, fully automatically through scripts. The server is configured to start on boot and stop when the instance shuts down.

### How will we do it?

The pipeline is split into two stages:

1. **Setting up AWS resources (Terraform):** Creates all AWS resources (the EC2 instance, a security group with the correct ports, and an SSH key pair.)
2. **Server configuration (Ansible):** Connects to the instance over SSH and installs Java, downloads the Minecraft server `.jar`, accepts the EULA, and sets up a `systemd` service so the server starts automatically on reboot and stops cleanly on shutdown.

`setup.sh` script ties both parts together.

## Pipeline Diagram - To give you an idea of the major steps in the pipeline

```
Your machine (Mac)
   │
   ├── 1. setup.sh generates SSH key
   │
   ├── 2. Terraform creates AWS resources
   │        ├── Security Group (ports 22 + 25565)
   │        ├── SSH Key Pair
   │        └── EC2 Instance (Ubuntu 24.04)
   │
   ├── 3. Ansible connects via SSH and configures the server
   │        ├── Installs Java 21
   │        ├── Downloads server.jar
   │        ├── Accepts EULA
   │        └── Sets up systemd service (auto-start on reboot)
   │
   └── 4. Minecraft server is live on port 25565
```

---

## Requirements

### Tools to Install

You will need the following tools installed before running anything. On macOS, most of these can be installed with Homebrew.

- [Terraform](https://developer.hashicorp.com/terraform/install) (>= 1.5) — used to provision AWS resources
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/index.html) (>= 2.14) — used to configure the server
```bash
pip install ansible
```

- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) (>= 2.0) — used to interact with AWS from the terminal
```bash
brew install awscli
```

- [nmap](https://nmap.org/download.html) — used to verify the Minecraft server is running
```bash
brew install nmap
```

### AWS Credentials

You will need your AWS credentials exported in your terminal before running anything. To find them, go to your [Modules](https://awsacademy.instructure.com/courses/166171/modules) > [AWS Academy Learner Lab](https://awsacademy.instructure.com/courses/166171/modules/2172928) > Launch AWS Academy Learner Lab. On the top right of the screen where you usually start your lab, click on **AWS Details**, then click under **AWS CLI** to see your credentials.

Once you have them, paste them into your terminal like this **make sure the names are uppercase exactly as shown:**

```bash
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_SESSION_TOKEN=your_session_token
```
### Are you using region us-east-1?

> **Note:** The default settings in `variables.tf` are already configured for `us-east-1`, so you do not need to change anything if you are using that region. If you want to customize things like the key pair name, security group name, instance type, or region, make your changes in `variables.tf`. Just make sure that any renamed variables are updated consistently across all files.

### Ready to go!

The `setup.sh` script handles everything else, including generating your SSH key pair and updating the Ansible inventory with the instance's IP. (Read the comments under inventory.ini and follow them AKA do not edit it manually.)

---

## How to Run

### 1. Clone this repository

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO.git
cd YOUR_REPO
```

### 2. Export your AWS credentials

```bash
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_SESSION_TOKEN=your_session_token
```

### 3. Make the scripts executable

```bash
chmod +x setup.sh
```

### 4. Run the setup script

```bash
./setup.sh
```

This single command will:
- Generate an SSH key pair at `~/.ssh/minecraftKey` (if one doesn't already exist)
- Run `terraform init` and `terraform apply` to create AWS resources
- Inject the EC2 public IP into `ansible/inventory.ini`
- Wait for the instance to become reachable over SSH
- Run the Ansible playbook to install and start the Minecraft server

The script will print the server's public IP address when it finishes.
> **Note:** If you are a visual learner, check out the [Pipeline Diagram](#pipeline-diagram) section for a visual breakdown of what happens when you run `setup.sh`.

### 5. Verify the server is running

Replace `<instance_public_ip>` with the IP printed by the setup script:

```bash
nmap -sV -Pn -p T:25565 <instance_public_ip>
```

You should see output like:

```
PORT      STATE SERVICE   VERSION
25565/tcp open  minecraft Minecraft 1.21.x
```

---

## Connecting to the Minecraft Server

1. Open **Minecraft Java Edition** on your computer
2. Click **Multiplayer**
3. Click **Add Server**
4. Enter the EC2 public IP as the **Server Address** (no port needed, 25565 is the default)
5. Click **Done**, then **Join Server**

---

## Resources & Sources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Ansible `systemd` Module](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/systemd_module.html)
- [Minecraft Server on Ubuntu](https://datawookie.dev/blog/2023-12-10-minecraft-server-on-ubuntu/) — reference for server setup steps
- [Setting Up a Minecraft Java Server on Amazon EC2](https://aws.amazon.com/blogs/gametech/setting-up-a-minecraft-java-server-on-amazon-ec2/) — reference for EC2 configuration
- [Minecraft Server Download](https://www.minecraft.net/en-us/download/server) — official server `.jar` source
