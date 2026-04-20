// Exercise 03 - Loops: Create multiple Storage Accounts with a for loop
// Learn: for loops, array iteration, index-based naming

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
      index: string(index)
    }
  }
]
