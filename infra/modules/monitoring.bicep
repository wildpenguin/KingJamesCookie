param location string
param tags object
param logName string
param appiName string

resource logs 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  name: logName
  location: location
  tags: tags
  properties: {
    sku: { name:'PerGB2018' }
    retentionInDays: 30
  }
}

resource appi 'Microsoft.Insights/components@2020-02-02' = {
  name: appiName
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logs.id
  }
}

output logName string = logs.name
output appInsightsConnectionString string = appi.properties.ConnectionString
