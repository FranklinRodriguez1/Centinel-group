using 'main.bicep'

param location = 'centralus'
param project = 'centinela'
param environment = 'dev'

param vnetName = 'vnet-centinela-dev'
param vnetAddressPrefix = '10.10.0.0/16'

param subnetAppName = 'snet-app'
param subnetAppPrefix = '10.10.1.0/26'
param subnetDataName = 'snet-data'
param subnetDataPrefix = '10.10.2.0/24'
param subnetPepName = 'snet-pep'
param subnetPepPrefix = '10.10.3.0/24'

param storageAccountName = 'stcentineladev001'
param blobContainerName = 'identity-documents'
param queueName = 'ingest'

param appServicePlanName = 'asp-centinela-dev'
param webAppName = 'app-centinela-dev'
param appServiceSku = 'B1'
param nodeVersion = '22-lts'

param tags = {
  project: 'centinela'
  environment: 'dev'
  week: '1'
  managedBy: 'bicep'
}
