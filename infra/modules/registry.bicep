param location string
param tags object
param name string
param myObjectId string

var roles = {
  imagePush: '8311e382-0749-4cb8-b61a-304f252e45ec'
}

resource acr 'Microsoft.ContainerRegistry/registries@2026-11-01' = {
  name: name
  location: location
  tags: tags
  sku: { name: 'Basic'}
  properties: { adminUserEnabled: false }
}

resource meCanPush 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(acr.id, myObjectId, 'acrpush')
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.imagePush)
    principalId: myObjectId
    principalType: 'User'
  }
}

output name string = acr.name
output loginServer string = acr.properties.loginServer
