param location string
param vnetName string
param vnetAddressPrefix string
param subnetAppName string
param subnetAppPrefix string
param subnetDataName string
param subnetDataPrefix string
param subnetPepName string
param subnetPepPrefix string
param tags object

resource nsgApp 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: 'nsg-${subnetAppName}'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'allow-https-outbound-azure'
        properties: {
          priority: 100
          direction: 'Outbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: 'Storage'
          destinationPortRange: '443'
          description: 'App subnet to Storage HTTPS — persist transactions and documents'
        }
      }
      {
        name: 'deny-all-outbound'
        properties: {
          priority: 4096
          direction: 'Outbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
          description: 'Default deny outbound'
        }
      }
    ]
  }
}

resource nsgData 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: 'nsg-${subnetDataName}'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'allow-from-app-subnet'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: subnetAppPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: subnetDataPrefix
          destinationPortRange: '443'
          description: 'Only app subnet may reach data plane (week 2 stores)'
        }
      }
      {
        name: 'deny-all-inbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
          description: 'Default deny inbound'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: subnetAppName
        properties: {
          addressPrefix: subnetAppPrefix
          networkSecurityGroup: {
            id: nsgApp.id
          }
          // Required for Storage firewall virtualNetworkRules (free ACL vs Private Endpoint)
          serviceEndpoints: [
            {
              service: 'Microsoft.Storage'
            }
          ]
          delegations: [
            {
              name: 'delegation-appService'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
            }
          ]
        }
      }
      {
        name: subnetDataName
        properties: {
          addressPrefix: subnetDataPrefix
          networkSecurityGroup: {
            id: nsgData.id
          }
        }
      }
      {
        name: subnetPepName
        properties: {
          addressPrefix: subnetPepPrefix
        }
      }
    ]
  }
}

output vnetName string = vnet.name
output vnetId string = vnet.id
output subnetAppId string = vnet.properties.subnets[0].id
output subnetDataId string = vnet.properties.subnets[1].id
