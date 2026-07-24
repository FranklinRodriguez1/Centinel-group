targetScope = 'resourceGroup'

@description('Azure region')
param location string

@description('Project name prefix')
param project string

@description('Environment name')
param environment string

@description('Virtual network name')
param vnetName string

@description('VNet address space')
param vnetAddressPrefix string

@description('App subnet name (App Service VNet integration)')
param subnetAppName string

@description('App subnet CIDR — minimum size for integration')
param subnetAppPrefix string

@description('Data subnet name (reserved week 2)')
param subnetDataName string

@description('Data subnet CIDR')
param subnetDataPrefix string

@description('Private endpoint subnet name')
param subnetPepName string

@description('Private endpoint subnet CIDR')
param subnetPepPrefix string

@description('Globally unique storage account name')
param storageAccountName string

@description('Blob container for identity documents')
param blobContainerName string

@description('Ingest queue name')
param queueName string

@description('App Service plan name')
param appServicePlanName string

@description('Web app name (globally unique)')
param webAppName string

@description('App Service SKU — lowest with VNet integration')
param appServiceSku string

@description('Node.js version on Linux App Service')
param nodeVersion string

@description('Resource tags')
param tags object

module network 'modules/network.bicep' = {
  name: 'network'
  params: {
    location: location
    vnetName: vnetName
    vnetAddressPrefix: vnetAddressPrefix
    subnetAppName: subnetAppName
    subnetAppPrefix: subnetAppPrefix
    subnetDataName: subnetDataName
    subnetDataPrefix: subnetDataPrefix
    subnetPepName: subnetPepName
    subnetPepPrefix: subnetPepPrefix
    tags: tags
  }
}

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    storageAccountName: storageAccountName
    blobContainerName: blobContainerName
    queueName: queueName
    subnetAppId: network.outputs.subnetAppId
    tags: tags
  }
}

module appservice 'modules/appservice.bicep' = {
  name: 'appservice'
  params: {
    location: location
    planName: appServicePlanName
    webAppName: webAppName
    skuName: appServiceSku
    nodeVersion: nodeVersion
    subnetAppId: network.outputs.subnetAppId
    storageAccountName: storage.outputs.storageAccountName
    blobContainerName: blobContainerName
    queueName: queueName
    tags: tags
  }
}

module identity 'modules/identity.bicep' = {
  name: 'identity'
  params: {
    webAppPrincipalId: appservice.outputs.principalId
    storageAccountName: storage.outputs.storageAccountName
  }
}

output webAppName string = appservice.outputs.webAppName
output webAppDefaultHost string = appservice.outputs.defaultHostName
output storageAccountName string = storage.outputs.storageAccountName
output vnetName string = network.outputs.vnetName
