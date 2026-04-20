// Exercise 02 - Parameters: Customizable Storage Account with parameters
// Learn: param types, decorators, parameter files, allowed values

@description('Azure region for the resources')
param location string = resourceGroup().location

@description('Name prefix for the storage account')
@minLength(3)
@maxLength(11)
param namePrefix string

@description('Storage SKU tier')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_ZRS'
])
param skuName string = 'Standard_LRS'

@description('Environment tag')
@allowed([
  'dev'
  'staging'
  'prod'
])
param environment string = 'dev'

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: '${namePrefix}${uniqueString(resourceGroup().id)}'
  location: location
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  tags: {
    environment: environment
    managedBy: 'bicep'
  }
}
