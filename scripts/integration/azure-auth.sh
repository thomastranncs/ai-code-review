#!/bin/bash
# Authenticate with Azure DevOps
az login --service-principal \
  -u $SERVICE_PRINCIPAL \
  -p $SERVICE_PRINCIPAL_SECRET \
  --tenant $TENANT_ID