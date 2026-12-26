targetScope = 'subscription'

param environmentName string = 'dev'
param location string = 'canadaeast'

@description('Entra object ID for role assignment')
param myObjectId string
@description('Sign-in name')
param myUpn string
@description('Public IP for the firewall rule')
param myIp string

param embeddingModel string
param embeddingModelVersion string
param chatModelName string
param chatModelVersion string

@description('Image to run')
param apiImage string = ''

var suffix = take(uniqueString(subscription().id, environmentName), 6)
var tags = {app: 'kjcookie', env: environmentName, managedBy: 'bicep'}

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: 'rg-kjcookie-${environmentName}'
  location: location
  tags: tags
}

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  scope: rg
  params: {
    location: location
    tags: tags
    logName: 'log-kjcookie-${environmentName}'
    appiName: 'appi-kjcookie-${environmentName}'
  }
}
