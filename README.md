# CloudForge – Azure DevOps Automation Platform

**Infrastructure as Code | Docker | Microsoft Azure | Terraform**

CloudForge is a hands-on DevOps engineering project focused on building and managing a cloud-hosted application using infrastructure as code, containerization, Azure networking and automated deployment practices.

The project currently provisions and manages Azure infrastructure through Terraform, stores container images in Azure Container Registry (ACR), and runs a Dockerized Nginx web application on an Ubuntu virtual machine.

---

## 1. Project Objectives

- Provision and manage Azure infrastructure using Terraform.
- Manage Terraform state remotely using Azure Blob Storage.
- Deploy a containerized web application using Docker.
- Store and distribute container images using Azure Container Registry.
- Use Azure managed identity for secure image-pull permissions.
- Configure virtual networks, subnets and network security rules.
- Establish a foundation for automated CI/CD and configuration management.

## 2. Architecture

```mermaid
flowchart TD
    A[Developer] --> B[Git Repository]
    B --> C[Application Source]
    C --> D[Docker Build]
    D --> E[Azure Container Registry]
    F[Terraform] --> G[Azure Infrastructure]
    F --> H[Azure Blob Remote State]
    G --> I[Ubuntu Linux VM]
    G --> J[Virtual Network and NSG]
    I --> K[Managed Identity]
    K --> E
    E --> I
    I --> L[Docker Container]
    L --> M[Nginx Web Application]
    M --> N[Public HTTP Access]
```

## 3. Technology Stack

| Category | Technology |
|---|---|
| Cloud Provider | Microsoft Azure |
| Infrastructure as Code | Terraform |
| Containerization | Docker |
| Container Registry | Azure Container Registry |
| Operating System | Ubuntu Server 24.04 LTS |
| Web Server | Nginx |
| Remote State | Azure Blob Storage |
| Authentication | Azure CLI / Microsoft Entra ID |
| Identity | Azure Managed Identity |
| Source Control | Git |

## 4. Azure Infrastructure

The development environment is hosted in Azure Central India.

| Resource | Configuration |
|---|---|
| Resource Group | rg-cloudforge-dev |
| Virtual Network | vnet-cloudforge-dev |
| VNet Address Space | 10.0.0.0/16 |
| Default Subnet | 10.0.0.0/24 |
| Web Subnet | 10.0.1.0/24 |
| Network Security Group | nsg-cloudforge-web |
| Virtual Machine | vm-cloudforge-dev |
| VM Operating System | Ubuntu Server 24.04 LTS |
| VM Size | Standard_D2ls_v5 |
| Public IP | Static Standard IPv4 |
| Container Registry | acrcforge1796040489 |
| Registry SKU | Basic |

### Network Security Rules

| Rule | Port | Protocol | Access |
|---|---:|---|---|
| SSH | 22 | TCP | Restricted source IP |
| HTTP | 80 | TCP | Internet |
| HTTPS | 443 | TCP | Internet |

SSH access is restricted to a configured source IP address. Update this rule when the authorized management IP changes.

## 5. Terraform Infrastructure Management

Terraform manages the existing Azure infrastructure through declarative configuration.

Implemented capabilities:

- Resource group and virtual network management.
- Subnet configuration.
- Network Security Group and security rules.
- Static public IP and network interface.
- Linux virtual machine management.
- Azure Container Registry management.
- Managed identity and AcrPull role assignment.
- Remote Terraform state management.

### Remote State Configuration

Terraform state is stored in Azure Blob Storage.

| Setting | Value |
|---|---|
| Storage Account | cloudforgetfstate179604 |
| Container | tfstate |
| State File | cloudforge-dev.tfstate |
| Backend | Azure Blob Storage |
| Authentication | Azure CLI / Microsoft Entra ID |

The remote state uses Azure Blob leases for state locking. Blob versioning and soft deletion provide additional recovery protection.

Do not commit Terraform state files, credentials or variable files to Git.

### Terraform Commands

Initialize Terraform:

```bash
cd terraform/environments/dev
terraform init
```

Format configuration:

```bash
terraform fmt -recursive
```

Validate configuration:

```bash
terraform validate
```

Review infrastructure changes:

```bash
terraform plan
```

Apply an approved plan:

```bash
terraform apply
```

View infrastructure outputs:

```bash
terraform output
```

List managed resources:

```bash
terraform state list
```

Always inspect the plan before applying changes to existing infrastructure.

## 6. Docker Application

The application is a lightweight static web application served by Nginx.

Application files:

```text
app/
├── Dockerfile
└── index.html
```

### Build the Docker Image

From the project root:

```bash
docker build -t cloudforge-web:v1 ./app
```

### Run Locally

```bash
docker run -d \
  --name cloudforge-local \
  -p 8080:80 \
  --restart unless-stopped \
  cloudforge-web:v1
```

Open:

```text
http://localhost:8080
```

### Azure Container Registry

The application image is stored in Azure Container Registry.

Login to Azure:

```bash
az login
```

Authenticate Docker with ACR:

```bash
az acr login --name acrcforge1796040489
```

Tag the image:

```bash
docker tag cloudforge-web:v1 \
  acrcforge1796040489.azurecr.io/cloudforge-web:v1
```

Push the image:

```bash
docker push \
  acrcforge1796040489.azurecr.io/cloudforge-web:v1
```

## 7. VM Container Deployment

The Ubuntu VM runs the application container using the image stored in ACR.

The VM has a system-assigned managed identity with the AcrPull role on the registry. This allows the VM to authenticate to ACR without storing registry passwords.

Connect to the VM:

```bash
ssh -i ~/Downloads/vm-cloudforge-dev_key.pem \
  azureuser@<VM_PUBLIC_IP>
```

Authenticate to ACR using the VM managed identity:

```bash
az login --identity

az acr login --name acrcforge1796040489
```

Pull the image:

```bash
sudo docker pull \
  acrcforge1796040489.azurecr.io/cloudforge-web:v1
```

Run the application:

```bash
sudo docker run -d \
  --name cloudforge-app \
  -p 80:80 \
  --restart unless-stopped \
  acrcforge1796040489.azurecr.io/cloudforge-web:v1
```

### Container Verification

```bash
sudo docker ps
sudo docker logs cloudforge-app
sudo docker inspect cloudforge-app
```

Test the application:

```bash
curl http://localhost
```

## 8. Application Access

Retrieve the current VM public IP:

```bash
terraform output -raw vm_public_ip
```

Open the application in a browser:

```text
http://<VM_PUBLIC_IP>
```

The deployed page displays the CloudForge application status and identifies Docker, Azure and Nginx as its platform technologies.

## 9. Repository Structure

```text
CloudForge/
│
├── app/
│   ├── Dockerfile
│   └── index.html
│
├── terraform/
│   └── environments/
│       └── dev/
│           ├── providers.tf
│           ├── variables.tf
│           ├── main.tf
│           ├── acr.tf
│           ├── outputs.tf
│           ├── backend.tf
│           └── .terraform.lock.hcl
│
├── .gitignore
└── README.md
```

## 10. Implementation Status

### Implemented

- [x] Azure resource group and networking.
- [x] Ubuntu Linux virtual machine.
- [x] Network security configuration.
- [x] Azure Container Registry.
- [x] VM managed identity and AcrPull permission.
- [x] Docker image build and deployment.
- [x] Nginx web application.
- [x] Terraform infrastructure configuration.
- [x] Terraform resources imported into state.
- [x] Azure Blob remote backend.
- [x] Terraform state locking.
- [x] Terraform outputs and validation.

### Planned

- [ ] GitHub repository integration.
- [ ] Azure DevOps CI pipeline.
- [ ] Automated Docker image build and push.
- [ ] Azure DevOps CD pipeline.
- [ ] Ansible configuration management.
- [ ] Automated VM application deployment.
- [ ] Development and production environments.
- [ ] Monitoring, logging and alerting.
- [ ] Deployment rollback strategy.
- [ ] Infrastructure security improvements.

## 11. Future CI/CD Workflow

The planned automated workflow is:

```text
Developer Push
      |
      v
GitHub Repository
      |
      v
Azure DevOps Pipeline
      |
      v
Build and Test
      |
      v
Docker Image Build
      |
      v
Push Image to ACR
      |
      v
Deploy to Azure VM
      |
      v
Application Health Check
```

The CI/CD workflow is a future implementation stage and is not yet configured.

## 12. Security Considerations

- Use SSH key-based VM authentication.
- Restrict SSH access to authorized IP addresses.
- Keep Terraform state out of source control.
- Use Azure Blob Storage remote state with Microsoft Entra ID authentication.
- Use managed identity for VM-to-ACR authentication.
- Keep secrets and private keys outside the repository.
- Review Terraform plans before applying infrastructure changes.
- Avoid exposing registry credentials or sensitive state information.

## 13. Project Learning Outcomes

CloudForge demonstrates practical experience with:

- Azure cloud infrastructure.
- Linux virtual machine administration.
- Terraform infrastructure as code.
- Terraform remote state and state locking.
- Docker image creation and container deployment.
- Azure Container Registry.
- Managed identities and role-based access control.
- Azure networking and security rules.
- Git-based project management.

---

**Project:** CloudForge  
**Environment:** Development  
**Cloud:** Microsoft Azure  
**Infrastructure as Code:** Terraform  
**Containerization:** Docker
