## Day 1
- **Did:** Created the opspilot repo, cloned it, added .gitignore, pushed.
- **Broke / confused me:** Forgot .gitignore at creation, added it afterward. Learned branches exist but haven't used one yet.
- **Next:** Install Azure CLI and Terraform, check with `az login` and `terraform -version`.


## Day 2
- **Did:** Set up WSL2 Ubuntu, moved the repo into ~/, installed Azure CLI and Terraform, signed up for the Azure free account, az login works
- **Broke / confused me:** az login said "No subscriptions found" because a Microsoft account is not a subscription. Fixed by signing up for Azure. Also started the project under /mnt/c by mistake.
- **Next:** Set budget alert, then start Terraform: resource group

## Day 3 - date you made the budget
- **Did:** Created a 50 budget with Actual alerts at 25/50/100%
- **Learned:** A budget only sends emails, it doesn't stop spending. Free credit lasts 30 days from sign-up.


## Day 4
- **Did:** Moved project to a personal laptop. First main.tf: init, plan, apply, destroy on rg-opspilot-dev (azurerm v4.81.0).
- **Learned:** resource "type" "nickname" { name = Azure name }. The type comes from provider docs and can't be changed. plan is safe, apply/destroy change Azure.
- **Next:** Add a storage account that references the resource group.


## Day 5 - 27 Nov 2026
- **Did:** Added a storage account that references the resource group (azurerm_resource_group.main.name / .location). Plan, apply, checked in portal, destroy.
- **Broke / confused me:** 403 RequestDisallowedByAzure. Student subscription has an allowed-regions policy (sys.regionrestriction): belgiumcentral, switzerlandnorth, italynorth, denmarkeast, swedencentral. RG was allowed in westeurope but the storage account wasn't, because the policy checks resources, not resource groups. Moved to swedencentral, RG was replaced (-/+).
- **Learned:** Partial apply keeps what was created in state. References make one change apply everywhere. Destroy goes in reverse dependency order.
- **Next:** Split into variables.tf and outputs.tf, add tags.

