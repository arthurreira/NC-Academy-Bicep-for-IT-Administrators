// Exercise 05 - Static Site: Deploy HTML pages live on the internet
// Learn: Storage static website hosting, blob upload, deployment scripts, real CI/CD
//
// After deployment, your HTML pages will be live at a public URL like:
// https://<storageaccount>.z6.web.core.windows.net

@description('Azure region for the resources')
param location string = resourceGroup().location

@description('Name prefix for the storage account (3-11 chars, lowercase)')
@minLength(3)
@maxLength(11)
param namePrefix string = 'stsite'

@description('Environment tag')
param environment string = 'dev'

// Storage Account with static website hosting enabled
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: '${namePrefix}${uniqueString(resourceGroup().id)}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  tags: {
    environment: environment
    managedBy: 'bicep'
  }
}

// Enable static website hosting on the storage account
resource staticWebsite 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
  properties: {}
}

// The $web container is auto-created when static website is enabled via management API
// We use a deployment script to enable static website and upload files
resource enableStaticSite 'Microsoft.Resources/deploymentScripts@2023-08-01' = {
  name: 'enable-static-site'
  location: location
  kind: 'AzureCLI'
  properties: {
    azCliVersion: '2.50.0'
    retentionInterval: 'PT1H'
    scriptContent: '''
      # Enable static website hosting
      az storage blob service-properties update \
        --account-name $STORAGE_ACCOUNT_NAME \
        --static-website \
        --index-document index.html \
        --404-document 404.html

      # Upload HTML pages to $web container
      echo '<!DOCTYPE html>
      <html>
      <head><title>Home</title>
      <style>body{font-family:Arial,sans-serif;margin:40px;background:#f5f5f5}h1{color:#333}nav{margin-bottom:20px}nav a{margin-right:15px;color:#0066cc;text-decoration:none}footer{margin-top:40px;color:#999;font-size:12px}</style>
      </head>
      <body>
        <nav><a href="index.html">Home</a> <a href="about.html">About</a> <a href="contact.html">Contact</a></nav>
        <h1>Welcome!</h1>
        <p>This site is hosted on Azure Storage, deployed with Bicep.</p>
        <footer>Environment: '"$ENVIRONMENT"'</footer>
      </body>
      </html>' > index.html

      echo '<!DOCTYPE html>
      <html>
      <head><title>About</title>
      <style>body{font-family:Arial,sans-serif;margin:40px;background:#f5f5f5}h1{color:#333}nav{margin-bottom:20px}nav a{margin-right:15px;color:#0066cc;text-decoration:none}</style>
      </head>
      <body>
        <nav><a href="index.html">Home</a> <a href="about.html">About</a> <a href="contact.html">Contact</a></nav>
        <h1>About Us</h1>
        <p>This project demonstrates deploying a static website to Azure using Bicep.</p>
      </body>
      </html>' > about.html

      echo '<!DOCTYPE html>
      <html>
      <head><title>Contact</title>
      <style>body{font-family:Arial,sans-serif;margin:40px;background:#f5f5f5}h1{color:#333}nav{margin-bottom:20px}nav a{margin-right:15px;color:#0066cc;text-decoration:none}</style>
      </head>
      <body>
        <nav><a href="index.html">Home</a> <a href="about.html">About</a> <a href="contact.html">Contact</a></nav>
        <h1>Contact</h1>
        <p>Reach us at hello@example.com</p>
      </body>
      </html>' > contact.html

      echo '<!DOCTYPE html>
      <html>
      <head><title>404 - Not Found</title>
      <style>body{font-family:Arial,sans-serif;margin:40px;background:#f5f5f5;text-align:center}h1{color:#cc0000}</style>
      </head>
      <body>
        <h1>404 - Page Not Found</h1>
        <p><a href="index.html">Go back home</a></p>
      </body>
      </html>' > 404.html

      # Upload all HTML files
      for file in *.html; do
        az storage blob upload \
          --account-name $STORAGE_ACCOUNT_NAME \
          --container-name '$web' \
          --name "$file" \
          --file "$file" \
          --content-type "text/html" \
          --overwrite
      done

      # Get and output the website URL
      WEBSITE_URL=$(az storage account show -n $STORAGE_ACCOUNT_NAME --query "primaryEndpoints.web" -o tsv)
      echo "{\"url\": \"$WEBSITE_URL\"}" > $AZ_SCRIPTS_OUTPUT_PATH
    '''
    environmentVariables: [
      {
        name: 'STORAGE_ACCOUNT_NAME'
        value: storageAccount.name
      }
      {
        name: 'ENVIRONMENT'
        value: environment
      }
    ]
  }
  dependsOn: [staticWebsite]
}

@description('The public URL of your static website')
output websiteUrl string = 'https://${storageAccount.name}.z6.web.core.windows.net'

@description('Storage account name')
output storageAccountName string = storageAccount.name

@description('Environment')
output environment string = environment
