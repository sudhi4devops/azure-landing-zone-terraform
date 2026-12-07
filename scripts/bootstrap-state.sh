#!/usr/bin/env bash
# Creates the storage account that holds Terraform remote state.
# Run once per subscription before the first `terraform init`.
set -euo pipefail

RG="${RG:-rg-tfstate}"
LOCATION="${LOCATION:-qatarcentral}"
SA="${SA:-sttfstatesudhi}"
CONTAINER="${CONTAINER:-tfstate}"

az group create --name "$RG" --location "$LOCATION" --output none

az storage account create \
  --name "$SA" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --sku Standard_ZRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --output none

az storage account blob-service-properties update \
  --account-name "$SA" \
  --resource-group "$RG" \
  --enable-versioning true \
  --enable-delete-retention true \
  --delete-retention-days 30 \
  --output none

az storage container create \
  --name "$CONTAINER" \
  --account-name "$SA" \
  --auth-mode login \
  --output none

echo "Remote state ready: $SA/$CONTAINER (versioning + soft delete enabled)"
