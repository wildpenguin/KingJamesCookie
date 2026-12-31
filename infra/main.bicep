targetScope = 'subscription'

param environmentName string = 'dev'
param location string = 'canadaeast'

@description('Entra object ID for role assignment')
param myObjectId string
@description('Sign-in name')
param myUpn string
@description('Public IP for the firewall rule')
param myIp string

param embeddingModelName string
param embeddingModelVersion string
param chatModelName string
param chatModelVersion string

@description('Image to run')
param apiImage string = ''

var suffix = take(uniqueString(subscription().id, environmentName), 6)
var tags = {app: 'cookie', env: environmentName, managedBy: 'bicep'}

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: 'rg-cookie-${environmentName}'
  location: location
  tags: tags
}

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  scope: rg
  params: {
    location: location
    tags: tags
    logName: 'log-cookie-${environmentName}'
    appiName: 'appi-cookie-${environmentName}'
  }
}

module ai 'modules/ai.bicep' = {
  name: 'ai'
  scope: rg
  params: {
    location: location
    tags: tags
    name: 'ai-cookie-${environmentName}-${suffix}'
    myObjectId: myObjectId
    embeddingModelName: embeddingModelName
    embeddingModelVersion: embeddingModelVersion
    chatModelName: chatModelName
    chatModelVersion: chatModelVersion
  }
}

module postgres 'modules/postgres.bicep' = {
  name: 'postgres'
  scope: rg
  params: {
    location: location
    tags: tags
    name: 'psql-cookie-${environmentName}-${suffix}'
    myObjectId: myObjectId
    myUpn: myUpn
    myIp: myIp
  }
}

module registry 'modules/registry.bicep' = {
  name: 'registry'
  scope: rg
  params: {
    location: location
    tags: tags
    name: 'rcookie${environmentName}${suffix}'
    myObjectId: myObjectId
  }
}

module app 'modules/app.bicep' = if (!empty(apiImage)) {
  name: 'app'
  scope: rg
  params: {
    location: location
    tags: tags
    envName: 'cae-cookie-${environmentName}'
    appName: 'ca-cookie-api-${environmentName}'
    identityName: 'id-cookie-api-${environmentName}'
    logName: monitoring.outputs.logName
    acrName: registry.outputs.name
    aiName: ai.outputs.name
    aiEndpoint: ai.outputs.endpoint
    pgHost: postgres.outputs.host
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
    image: apiImage
  }
}

output aiEndpoint string = ai.outputs.endpoint
output pgHost string = postgres.outputs.host
output acrName string = registry.outputs.name
output acrLoginServer string = registry.outputs.loginServer
