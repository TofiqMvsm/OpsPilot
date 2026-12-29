## Day 1
- **Did:** Created the opspilot repo, cloned it, added .gitignore, pushed.
- **Broke / confused me:** Forgot .gitignore at creation, added it afterward. Learned branches exist but haven't used one yet.
- **Next:** Install Azure CLI and Terraform, check with `az login` and `terraform -version`.


## Day 2
- **Did:** Set up WSL2 Ubuntu, moved the repo into ~/, installed Azure CLI and Terraform, signed up for the Azure free account, az login works
- **Broke / confused me:** az login said "No subscriptions found" because a Microsoft account is not a subscription. Fixed by signing up for Azure. Also started the project under /mnt/c by mistake.
- **Next:** Set budget alert, then start Terraform: resource group

## Day 3
- **Did:** Created a 50 budget with Actual alerts at 25/50/100%
- **Learned:** A budget only sends emails, it doesn't stop spending. Free credit lasts 30 days from sign-up.


## Day 4
- **Did:** Moved project to a personal laptop. First main.tf: init, plan, apply, destroy on rg-opspilot-dev (azurerm v4.81.0).
- **Learned:** resource "type" "nickname" { name = Azure name }. The type comes from provider docs and can't be changed. plan is safe, apply/destroy change Azure.
- **Next:** Add a storage account that references the resource group.


## Day 5 
- **Did:** Added a storage account that references the resource group (azurerm_resource_group.main.name / .location). Plan, apply, checked in portal, destroy.
- **Broke / confused me:** 403 RequestDisallowedByAzure. Student subscription has an allowed-regions policy (sys.regionrestriction): belgiumcentral, switzerlandnorth, italynorth, denmarkeast, swedencentral. RG was allowed in westeurope but the storage account wasn't, because the policy checks resources, not resource groups. Moved to swedencentral, RG was replaced (-/+).
- **Learned:** Partial apply keeps what was created in state. References make one change apply everywhere. Destroy goes in reverse dependency order.
- **Next:** Split into variables.tf and outputs.tf, add tags.



## Day 6 
- **Did:** Split into main.tf, variables.tf, outputs.tf. Added tags variable (map), outputs for RG name and blob endpoint. Ran fmt + validate before plan.
- **Learned:** var.x to use a variable. Outputs need the full address (type.nickname.attribute). fmt only changes style, validate checks logic offline. Blob = file, endpoint = URL.
- **Broke / confused me:** Output without the resource address, typo in variable name that Terraform didn't catch because the variable was unused.
- **Next:** Look at the state file, then remote state in a storage account.




## Day 7
- **Did:**
  - Explored state: `terraform state list`, `terraform state show`, read the tfstate file.
  - Wrote `scripts/bootstrap-tfstate.sh`: resource group `rg-opspilot-tfstate`, storage account, blob versioning + soft delete (7 days), `tfstate` container, role assignment.
  - Added `backend "azurerm"` (key `dev.terraform.tfstate`, `use_azuread_auth = true`) and ran `terraform init -migrate-state`.
  - Deleted local `terraform.tfstate` and `.backup`, confirmed `plan` still works from remote state.
- **Learned:**
  - Terraform reads state on every plan/apply/destroy. Losing it means orphaned resources (fix: backup, versioning, `terraform import`).
  - Remote backend: team and pipeline share one state, locking stops two applies at once, versioning replaces `tfstate.backup`.
  - Management plane vs data plane: subscription Owner can create storage accounts but can't read blobs. Data access needs Storage Blob Data Contributor.
- **Broke / confused me:**
  - `init -migrate-state` failed: 403 AuthorizationPermissionMismatch. Fixed by assigning Storage Blob Data Contributor scoped to the state storage account, waited a few minutes.
- **Next:** Phase 2, write a Dockerfile from scratch for a small Python script.



## Day 8
- **Did:**
  - Installed Docker Desktop (per-user, WSL 2 backend), turned on WSL integration.
  - Wrote app/main.py: prints a message, reads ENVIRONMENT with a default.
  - Wrote my first Dockerfile from the docs: FROM python slim (pinned), WORKDIR, COPY, ENV, CMD exec form. Built and ran it.
  - Hardened it: system user appuser (useradd -r -M), USER instruction, .dockerignore.
- **Learned:**
  - Layer order: rarely-changing first (useradd), often-changing last (COPY), so edits don't rebuild everything.
  - Files copied before USER belong to root, so the app can read but not modify its own code.
  - .dockerignore: one pattern per line, **/ = any folder. Docker still reads an ignored Dockerfile to build.


## Day 9
- **Did:** FastAPI app with GET /health, requirements.txt, Dockerfile installs dependencies before copying code. Ran with -p 8000:8000, curl and /docs work. Reached it from another laptop over eduroam.
- **Learned:** venv because Ubuntu blocks system pip. FastAPI = logic, Uvicorn = server, main:app = file:variable. Exec form needs every flag and value as separate items. App must listen on 0.0.0.0 inside the container. -p laptop:container. EXPOSE is only documentation.
- **Broke:** pip install without -r, "--host 0.0.0.0" as one argument, -rm instead of --rm, __pycache__ almost committed.
- **Next:** Phase 3, GitHub Actions.



## Day 10
- **Did:** First GitHub Actions workflow (.github/workflows/ci.yml) on pull requests to main: checkout, echo, ls, branch name. Broke it on purpose three ways.
- **Next:** Session 2, terraform fmt -check and validate in the workflow.

## Day 11
- **Did:** terraform-checks job: setup-terraform pinned to 1.17.2, fmt -check, init -backend=false, validate, with working-directory terraform. Broke fmt and validate on purpose, both failed the PR.
- **Learned:** every uses: needs @version. with: passes inputs to actions. Without working-directory the job checks an empty folder and passes. /terraform = disk root, terraform = relative to the repo. steps must sit at the job level, not inside defaults. -backend=false skips remote state.



## Day 12
- **Did:** docker-build job: builds app/ with tag opspilot:${{ github.sha }} (job env), runs it detached with --name, smoke tests /health with curl, shows logs and cleans up with if: always(). Two jobs run in parallel on separate runners.
- **Learned:** CI builds from scratch, my laptop image isn't there. Tag = name:label, commit SHA makes every image traceable. -d so the step doesn't wait forever, --name so later steps can find the container. if: always() runs logs/cleanup even after failure. GitHub runs bash with -e -o pipefail.
- **Broke:** smoke test failed at 0s with curl (56) connection reset. Docker's port proxy resets while the app is still starting, and --retry doesn't cover resets. Empty Docker logs confirmed it was timing. Fixed with --retry-all-errors.
- **Next:** Session 4, OIDC: GitHub logs into Azure.


## Day 13
- **Did:** OIDC login from GitHub Actions to Azure. scripts/bootstrap-oidc.sh creates the app registration, service principal, federated credential and two roles. Added the azure-login job.
- **Learned:** App registration = the identity, service principal = its account that gets roles, federated credential = who may use it. A role assignment is who + what + where. New GitHub repos have owner and repo ID numbers in the subject, so old tutorials don't match.
- **Broke:** JSON pasted straight into the script, missing $ on variables, role name without quotes.
- **Next:** Session 5, terraform plan on pull requests.



## Day 14
- **Did:** terraform-plan job runs on every pull request, using OIDC and the real remote state. Replaced the azure-login test job. Wrote the README.
- **Learned:** Terraform logs in by itself through the ARM_ variables, so azure/login isn't needed. A wrong secret name gives an empty value, not an error. -input=false stops it waiting for an answer.
- **Next:** Session 6, terraform apply after merge.
