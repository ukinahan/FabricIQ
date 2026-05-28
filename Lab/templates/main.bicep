@description('Azure region for all resources.')
param location string

@description('Azure AI Foundry resource (hub) name.')
param foundryHubName string

@description('Azure AI Foundry project name.')
param foundryProjectName string

@description('Foundry resource SKU.')
@allowed([
  'S0'
])
param foundrySkuName string = 'S0'

resource foundryHub 'Microsoft.CognitiveServices/accounts@2025-04-01-preview' = {
  name: foundryHubName
  location: location
  kind: 'AIServices'
  identity: {
    type: 'SystemAssigned'
  }
  sku: {
    name: foundrySkuName
  }
  properties: {
    customSubDomainName: foundryHubName
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: false
    allowProjectManagement: true
  }
}

resource foundryProject 'Microsoft.CognitiveServices/accounts/projects@2025-04-01-preview' = {
  parent: foundryHub
  name: foundryProjectName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
  }
}

output aiFoundryName string = foundryHub.name
output aiFoundryProjectName string = foundryProject.name
output aiFoundryEndpoint string = foundryHub.properties.endpoint
