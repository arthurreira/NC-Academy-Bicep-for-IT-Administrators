// Exercise 04 - Outputs: Deploy resources and return useful information
// Learn: output keyword, string interpolation, array mapping, resource properties

@description('Azure region for the resources')
param location string = resourceGroup().location

@description('List of storage account configs to create')
param storageAccounts array = [
  {
    suffix: 'web'
    sku: 'Standard_LRS'
  }
  {
    suffix: 'data'
    sku: 'Standard_LRS'
  }
  {
    suffix: 'logs'
    sku: 'Standard_LRS'
  }
]

@description('Environment tag')
param environment string = 'dev'

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = [
  for (account, index) in storageAccounts: {
    name: 'st${account.suffix}${uniqueString(resourceGroup().id)}'
    location: location
    sku: {
      name: account.sku
    }
    kind: 'StorageV2'
    tags: {
      environment: environment
      purpose: account.suffix
    }
  }
]

@description('Names of all created storage accounts')
output storageAccountNames array = [for (account, i) in storageAccounts: storage[i].name]

@description('Primary endpoints of all storage accounts')
output primaryEndpoints array = [for (account, i) in storageAccounts: storage[i].properties.primaryEndpoints.blob]

@description('Total number of storage accounts created')
output accountCount int = length(storageAccounts)

@description('Environment deployed to')
output deployedEnvironment string = environment

@description('Resource group used')
output resourceGroupName string = resourceGroup().name
