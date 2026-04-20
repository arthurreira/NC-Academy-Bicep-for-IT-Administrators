// Exercise 01 - Basics: Deploy a single Azure Storage Account
// Learn: resource declaration, required properties, naming

@description('Azure region for the resources')
param location string = resourceGroup().location

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stbasics${uniqueString(resourceGroup().id)}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
}
