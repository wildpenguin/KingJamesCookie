using '../main.bicep'

param environmentName = 'dev'
param location = 'canadaeast'
param myObjectId = readEnvironmentVariable('MY_OBJECT_ID', '')
param myUpn = readEnvironmentVariable('MY_UPN', '')
param myIp = readEnvironmentVariable('MY_IP', '')

param embeddingModelName = 'text-embedding-3-small'
param embeddingModelVersion = '1'
param chatModelName = 'gpt-4.1-mini'
param chatModelVersion = '2025-04-14'

param apiImage = readEnvironmentVariable('API_IMAGE', '')
