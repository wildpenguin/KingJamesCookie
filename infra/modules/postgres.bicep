param location string
param tags object
param name string
param myObjectId string
param myUpn string
param myIp string

resource pg 'Microsoft.DBforPostgreSQL/flexibleServers@2026-10-01' = {
  name: name
  location: location
  tags: tags
  sku: { name: 'Standard_B1ms', tier: 'Burstable' }
  properties: {
    version: '16'
    storage: { storageSizeGB: 32 }
    backup: {backupRetentionDays: 1, geoRedundantBackup: 'Disabled' }
    highAvailability: { mode: 'Disabled' }
    network: { publicNetworkAccess: 'Enabled' }
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: 'Disabled'
      tenantId: tenant().tenantId
    }
  }
}

resource allowVector 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-10-01' = {
  parent: pg
  name: 'azure.extensions'
  properties: { value: 'VECTOR', source: 'user-override' }
}

resource admin 'Microsoft.DBforPostgreSQL/flexibleServers/administrators@2026-10-01' = {
  parent: pg
  name: myObjectId
  properties: { principalName: myUpn, principalType: 'User', tenantId: tenant().tenantId }
  dependsOn: [ allowVector ]
}

resource db 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-10-01' = {
  parent: pg
  name: 'cookiedb'
  dependsOn: [ admin ]
}

resource myIpRule 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-10-01' = {
  parent: pg
  name: 'my-ip'
  properties: { startIpAddress: myIp, endIpAddress: myIp }
  dependsOn: [ db ]
}

resource azureRule 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-10-01' = {
  parent: pg
  name: 'allow-azure-services'
  properties: { startIpAddress: '0.0.0.0', endIpAddress: '0.0.0.0' }
  dependsOn: [ myIpRule ]
}

output name string = pg.name
output host string = pg.properties.fullyQualifiedDomainName
