using './main.bicep'

param environment = 'staging'
param storageAccounts = [
  {
    suffix: 'web'
    sku: 'Standard_LRS'
  }
  {
    suffix: 'data'
    sku: 'Standard_GRS'
  }
]
