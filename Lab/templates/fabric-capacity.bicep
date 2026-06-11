targetScope = 'resourceGroup'

@description('Name of the Fabric capacity resource.')
param capacityName string

@description('Azure region for the Fabric capacity.')
param capacityLocation string

@description('Fabric capacity SKU name (for example: F2, F4, F8).')
param skuName string = 'F2'

@description('Fabric capacity SKU tier (typically Fabric).')
param skuTier string = 'Fabric'

@description('UPNs/object IDs to assign as Fabric capacity administrators.')
param administrators array = []

resource fabricCapacity 'Microsoft.Fabric/capacities@2023-11-01' = {
  name: capacityName
  location: capacityLocation
  sku: {
    name: skuName
    tier: skuTier
  }
  properties: {
    administration: {
      members: administrators
    }
  }
}

output fabricCapacityId string = fabricCapacity.id
