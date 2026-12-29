# OpsPilot
 
![CI](https://github.com/TofiqMvsm/OpsPilot/actions/workflows/ci.yml/badge.svg)
 
An alert-intake API for on-call teams, built on Azure with Terraform, Docker and GitHub Actions.
 
> **Status: in progress.** The infrastructure code, container and CI pipeline work today. The alert features and the Azure deployment are next. See the [roadmap](#roadmap).
 
## The problem
 
Monitoring tools can send on-call engineers thousands of alerts a day. Many are duplicates or known issues, so the urgent ones are easy to miss.
 
OpsPilot will receive those alerts through an API, store them, and sort them into duplicate, minor and urgent.
 
## What works today
 
- **API:** a FastAPI service with a `/health` endpoint
- **Container:** a Docker image that runs as a non-root user
- **Infrastructure:** Azure resources defined in Terraform, with remote state in Azure Storage
- **CI:** every pull request checks the Terraform code, then builds and tests the image
- **Azure login:** GitHub Actions signs in to Azure with OIDC, so no password is stored
 
## How it works
 
```mermaid
flowchart LR
    PR[Pull request] --> TF[Check Terraform]
    PR --> DK[Build and test image]
    PR --> LG[Log in to Azure with OIDC]
    TF --> M[Merge to main]
    DK --> M
    LG --> M
```
 
## Tech stack
 
| Area | Tools |
|---|---|
| API | Python, FastAPI, Uvicorn |
| Container | Docker |
| Infrastructure | Terraform, Azure |
| CI | GitHub Actions |
| Identity | Microsoft Entra ID, OIDC |
| Scripts | Bash, Azure CLI |
 
## Project structure
 
```
.
├── .github/workflows/ci.yml   # Checks that run on every pull request
├── app/                       # FastAPI app and Dockerfile
├── scripts/                   # One-time Azure setup scripts
├── terraform/                 # Azure infrastructure
└── learning-log.md            # What I did, what broke and how I fixed it
```
 
## Run it locally
 
You only need Docker.
 
```bash
git clone https://github.com/TofiqMvsm/OpsPilot.git
cd OpsPilot/app
docker build -t opspilot:dev .
docker run --rm -p 8000:8000 -e ENVIRONMENT=dev opspilot:dev
```
 
In a second terminal:
 
```bash
curl http://localhost:8000/health
```
 
```json
{"status":"ok","environment":"dev"}
```
 
Interactive API docs are at http://localhost:8000/docs.
 
## Deploy the infrastructure
 
You need an Azure subscription, the Azure CLI and Terraform.
 
Storage account names are unique across all of Azure, so first change them to your own in `scripts/bootstrap-tfstate.sh`, `terraform/main.tf` and `terraform/variables.tf`.
 
```bash
az login
bash scripts/bootstrap-tfstate.sh   # creates the storage for Terraform state
 
cd terraform
terraform init
terraform plan
terraform apply
```
 
Your account needs the **Storage Blob Data Contributor** role on the state storage account. Being the subscription owner isn't enough to read the state file.
 
Remove everything when you're done:
 
```bash
terraform destroy
```
 
## Design decisions
 
- **Separate storage for Terraform state.** It has its own resource group, so `terraform destroy` can't delete it. Versioning and soft delete protect the file.
- **OIDC instead of a stored password.** GitHub gets short-lived access on each run, and Azure only trusts pull request runs from this exact repo.
- **Dependencies installed before the code is copied.** Changing the app doesn't reinstall every package, so builds stay fast.
- **Same Terraform version everywhere.** CI uses the version I use locally, so both give the same results.
 
## Roadmap
 
- [x] Terraform with remote state in Azure
- [x] Docker image with a non-root user
- [x] CI checks for Terraform and Docker
- [x] OIDC login from GitHub Actions to Azure
- [ ] `terraform plan` on pull requests
- [ ] `terraform apply` after merge, with approval
- [ ] `POST /alerts` with validation and tests
- [ ] Deploy to Azure Container Apps
- [ ] Store alerts and sort them by urgency
- [ ] Monitoring dashboard and alerts
- [ ] Separate dev and prod environments
 
## Learning log
 
I'm building this project to learn cloud engineering. The [learning log](learning-log.md) records what I did each session, what broke and how I fixed it.
 
