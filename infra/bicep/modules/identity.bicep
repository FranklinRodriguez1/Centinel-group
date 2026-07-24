param webAppPrincipalId string
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

// Data-plane roles for Service (Managed Identity) — each tied to a system operation
var storageBlobDataContributor = 'ba92f5b4-2d11-453d-a458-4a1c75df4660' // upload identity docs
var storageQueueDataContributor = '974c5e8b-45b9-4653-ba55-5f855dd0fb88' // ingest queue write/read validation

resource blobRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, webAppPrincipalId, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: webAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource queueRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, webAppPrincipalId, storageQueueDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageQueueDataContributor)
    principalId: webAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}
