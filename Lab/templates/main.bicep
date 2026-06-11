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

@description('Foundry resource kind.')
param foundryKind string = 'AIServices'

@description('Public network access setting.')
param foundryPublicNetworkAccess string = 'Enabled'

@description('Disable local auth flag.')
param foundryDisableLocalAuth bool = false

@description('Allow project management flag.')
param foundryAllowProjectManagement bool = true

@description('Managed identity type for Foundry hub.')
param foundryHubIdentityType string = 'SystemAssigned'

@description('Managed identity type for Foundry project.')
param foundryProjectIdentityType string = 'SystemAssigned'

resource foundryHub 'Microsoft.CognitiveServices/accounts@2025-04-01-preview' = {
  name: foundryHubName
  location: location
  kind: foundryKind
  identity: {
    type: foundryHubIdentityType
  }
  sku: {
    name: foundrySkuName
  }
  properties: {
    customSubDomainName: foundryHubName
    publicNetworkAccess: foundryPublicNetworkAccess
    disableLocalAuth: foundryDisableLocalAuth
    allowProjectManagement: foundryAllowProjectManagement
  }
}

resource foundryProject 'Microsoft.CognitiveServices/accounts/projects@2025-04-01-preview' = {
  parent: foundryHub
  name: foundryProjectName
  location: location
  identity: {
    type: foundryProjectIdentityType
  }
  properties: {
  }
}

output aiFoundryName string = foundryHub.name
output aiFoundryProjectName string = foundryProject.name
output aiFoundryEndpoint string = foundryHub.properties.endpoint
