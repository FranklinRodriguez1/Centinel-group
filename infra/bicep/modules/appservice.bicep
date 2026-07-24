param location string
param planName string
param webAppName string
param skuName string
param nodeVersion string
param subnetAppId string
param storageAccountName string
param blobContainerName string
param queueName string
param tags object

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: planName
  location: location
  tags: tags
  sku: {
    name: skuName
    tier: 'Basic'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

resource webapp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  tags: tags
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    virtualNetworkSubnetId: subnetAppId
    siteConfig: {
      linuxFxVersion: 'NODE|${nodeVersion}'
      alwaysOn: false
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'AZURE_STORAGE_ACCOUNT_NAME'
          value: storageAccountName
        }
        {
          name: 'AZURE_BLOB_CONTAINER_NAME'
          value: blobContainerName
        }
        {
          name: 'AZURE_QUEUE_NAME'
          value: queueName
        }
        {
          name: 'WEBSITE_RUN_FROM_PACKAGE'
          value: '1'
        }
      ]
    }
  }
}

// Required for storage firewall + VNet rules on some setups
resource vnetSwift 'Microsoft.Web/sites/networkConfig@2023-12-01' = {
  parent: webapp
  name: 'virtualNetwork'
  properties: {
    subnetResourceId: subnetAppId
    swiftSupported: true
  }
}

output webAppName string = webapp.name
output defaultHostName string = webapp.properties.defaultHostName
output principalId string = webapp.identity.principalId
output planId string = plan.id
