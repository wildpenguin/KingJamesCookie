param location string
param tags object
param envName string
param appName string
param identityName string
param logName string
param acrName string
param aiName string
param aiEndpoint string
param pgHost string
param appInsightsConnectionString string
param image string

var roles = {
  acrpull : '7f951dda-4ed3-4680-a7ca-43fe172d538d'
  airole: '5e0bd9bd-7b93-4f28-af87-19fc36ad61bd'
}

resource logs 'Microsoft.OperationalInsights/workspaces@2026-03-01' existing = { name: logName }
resource acr 'Microsoft.ContainerRegistry/registries@2026-11-01' existing = { name: acrName }
resource ai 'Microsoft.CognitiveServices/accounts@2026-11-01' existing = { name: aiName }

resource id 'Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30' = {
  name: identityName
  location: location
  tags: tags
}

resource canPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(acr.id, id.id, 'acrpull')
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsfot.Authorization/roleDefinitions', roles.acrpull)
    principalId: id.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource canCallModels 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(ai.id, id.id, 'openai-user')
  scope: ai
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.airole)
    principalId: id.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource env 'Microsoft.App/managedEnvironments@2026-07-01' = {
  name: envName
  location: location
  tags: tags
  properties: {
    workloadProfiles: [ { name: 'Consumption', workloadProfileType: 'Consumption' } ]
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
  }
}

resource api 'Microsoft.App/containerApps@2026-07-01' = {
  name: appName
  location: location
  tags: tags
  identity: { type: 'UserAssigned', userAssignedIdentities: { '${id.id}': {} } }
  properties: {
    managedEnvironmentId: env.id
    workloadProfileName: 'Consumption'
    configuration: {
      ingress: { external: true, targetPort: 8080 }
      registries: [ {server: acr.properties.loginServer, identity: id.id } ]
    }
    template: {
      containers: [
        {
          name: 'api'
          image: image
          resources: { cpu: json('0.5'), memory: '1Gi' }
          env: [
            { name: 'AZURE_CLIENT_ID', value: id.properties.clientId }
            { name: 'AI_ENDPOINT', value: aiEndpoint }
            { name: 'PG_HOST', value: pgHost }
            { name: 'PG_USER', value: identityName }
            { name: 'APPLICATIONINSIGHTS_CONNECTION_STRING', value: appInsightsConnectionString }
          ]
        }
      ]
      scale: { minReplicas: 0, maxReplicas: 2 }
    }
  }
  dependsOn: [ canPull ]
}

output url string = 'https://${api.properties.configuration.ingress.fqdn}'
