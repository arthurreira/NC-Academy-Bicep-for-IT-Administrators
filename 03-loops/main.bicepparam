using './main.bicep'

param environment = 'dev'
param storageAccounts = [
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
