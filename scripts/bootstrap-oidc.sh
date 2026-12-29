#!/usr/bin/env bash

set -euo pipefail


APP_NAME="opspilot-github"
STATE_RG="rg-opspilot-tfstate"
STATE_SA="sttfstateopspilot"
OWNER_ID="107775853"
REPO_ID="1454636058"



SA_ID=$(az storage account show --name "$STATE_SA" --resource-group "$STATE_RG" --query id -o tsv)
SUB_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)


# Creating the identity GitHub will use, and save its ID
APP_ID=$(az ad app create --display-name "$APP_NAME" --query appId -o tsv)


# Creating the account for that identity
az ad sp create --id "$APP_ID"


# Trust only pull request runs from this exact repo
PARAMS=$(cat <<EOF
{
  "name": "github-pull-request",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:TofiqMvsm@${OWNER_ID}/OpsPilot@${REPO_ID}:pull_request",
  "audiences": ["api://AzureADTokenExchange"]
}
EOF
)

az ad app federated-credential create --id "$APP_ID" --parameters "$PARAMS"

# Let GitHub create, change and delete resources in the subscription
az role assignment create --assignee "$APP_ID" --role "Contributor" --scope "/subscriptions/$SUB_ID"


# Let GitHub read and write the Terraform state file
az role assignment create --assignee "$APP_ID" --role "Storage Blob Data Contributor" --scope "$SA_ID"


echo "AZURE_CLIENT_ID: $APP_ID"
echo "AZURE_TENANT_ID: $TENANT_ID"
echo "AZURE_SUBSCRIPTION_ID: $SUB_ID"
