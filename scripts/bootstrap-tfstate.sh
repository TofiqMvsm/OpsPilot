#!/usr/bin/env bash


set -euo pipefail


RG_NAME="rg-opspilot-tfstate"
LOCATION="swedencentral"
SA_NAME="sttfstateopspilot
CONTAINER_NAME="tfstate"


# Resource Group Creation
az group create --name "$RG_NAME" --location "$LOCATION"


# Storage Account Creation
az storage account create --name "$SA_NAME" \
       	--resource-group "$RG_NAME" \
       	--location "$LOCATION" \
	--sku Standard_LRS \
	--min-tls-version TLS1_2 \ 
	--allow-blob-public-access false

# Changing Properties
az storage account blob-service-properties update --account-name "$SA_NAME" \
--resource-group "$RG_NAME" \
--enable-versioning true \
--enable-delete-retention true \  
--delete-retention-days 7

# Container Creation
az storage container create --name "$CONTAINER_NAME" --account-name "$SA_NAME" --auth-mode login



echo "Done. State storage: $SA_NAME / $CONTAINER_NAME"
