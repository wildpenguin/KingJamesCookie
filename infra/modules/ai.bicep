param location string
param tags object
param name string
param myObjectId string
param embeddingModelName string
param embeddingModelVersion string
param chatModelName string
param chatModelVersion string

var roles = {
  openAiUser: '5e0bd9bd-7b93-4f28-af87-19fc36ad61bd'
  acrPull:    '7f951dda-4ed3-4680-a7ca-43fe172d538d'
  acrPush:    '8311e382-0749-4cb8-b61a-304f252e45ec'
}

resource ai 'Microsoft.CognitiveServices/accounts@2026-11-01' = {
  name: name
  location: location
  tags: tags
  kind: 'AIServices'
  sku: { name: 'S0' }
  identity: { type: 'SystemAssigned' }
  properties: {
    customSubDomainName: name
    disableLocalAuth: true
    publicNetworkAccess: 'Enabled'
  }
}

resource embedding 'Microsoft.CognitiveServices/accounts/deployments@2026-11-01' = {
  parent: ai
  name: 'embedding'
  sku: { name: 'GlobalStandard', capacity: 50 }
  properties: {
    model: { format: 'OpenAI', name: embeddingModelName, version: embeddingModelVersion }
  }
}

resource chat 'Microsoft.CognitiveServices/accounts/deployments@2026-11-01' = {
  parent: ai
  name: 'chat'
  sku: { name: 'GlobalStandard', capacity: 50 }
  properties: {
    model: { format: 'OpenAI', name: chatModelName, version: chatModelVersion }
  }
  dependsOn: [ embedding ]
}

resource aiRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(ai.id, myObjectId, 'openai-user')
  scope: ai
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.openAiUser)
    principalId: myObjectId
    principalType: 'User'
  }
}

output id string = ai.id
output name string = ai.name
output endpoint string = 'https://${name}.openai.azure.com/'
