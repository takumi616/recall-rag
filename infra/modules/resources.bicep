targetScope = 'resourceGroup'

@description('Azure region for the resources')
param location string = 'japaneast'

@description('Deployment environment')
@allowed([
  'dev'
  'prod'
])
param environment string

@description('Microsoft Foundry resource name')
param foundryName string

@description('Chat model name')
param chatModelName string

@description('Chat model version')
param chatModelVersion string

@description('Chat model deployment name')
param chatDeploymentName string

@description('Embedding model name')
param embeddingModelName string

@description('Embedding model version')
param embeddingModelVersion string

@description('Embedding model deployment name')
param embeddingDeploymentName string

@description('Microsoft Foundry project name')
param projectName string

@description('Foundry IQ service name')
param foundryIqName string


// ------------------------------------------------------------
// Microsoft Foundry
// ------------------------------------------------------------

resource foundry 'Microsoft.CognitiveServices/accounts@2025-06-01' = {
  name: foundryName
  location: location

  kind: 'AIServices'

  sku: {
    name: 'S0'
  }

  identity: {
    type: 'SystemAssigned'
  }

  properties: {
    allowProjectManagement: true
    customSubDomainName: foundryName
    publicNetworkAccess: 'Enabled'
  }

  tags: {
    project: 'recall-rag'
    environment: environment
  }
}


// ------------------------------------------------------------
// Chat Model: gpt-5-mini
// ------------------------------------------------------------

resource chatModel 'Microsoft.CognitiveServices/accounts/deployments@2025-06-01' = {
  parent: foundry
  name: chatDeploymentName

  sku: {
    name: 'GlobalStandard'
    capacity: 1
  }

  properties: {
    model: {
      format: 'OpenAI'
      name: chatModelName
      version: chatModelVersion
    }
  }
}


// ------------------------------------------------------------
// Embedding Model: text-embedding-3-small
// ------------------------------------------------------------

resource embeddingModel 'Microsoft.CognitiveServices/accounts/deployments@2025-06-01' = {
  parent: foundry
  name: embeddingDeploymentName

  dependsOn: [
    chatModel
  ]

  sku: {
    name: 'GlobalStandard'
    capacity: 1
  }

  properties: {
    model: {
      format: 'OpenAI'
      name: embeddingModelName
      version: embeddingModelVersion
    }
  }
}


// ------------------------------------------------------------
// Microsoft Foundry Project
// ------------------------------------------------------------

resource foundryProject 'Microsoft.CognitiveServices/accounts/projects@2025-06-01' = {
  parent: foundry
  name: projectName
  location: location

  dependsOn: [
    embeddingModel
  ]

  identity: {
    type: 'SystemAssigned'
  }

  properties: {
    displayName: projectName
    description: 'Microsoft Foundry project for Recall RAG'
  }
}


// ------------------------------------------------------------
// Foundry IQ
// ------------------------------------------------------------

resource foundryIq 'Microsoft.Search/searchServices@2025-05-01' = {
  name: foundryIqName
  location: location

  sku: {
    name: 'free'
  }

  identity: {
    type: 'SystemAssigned'
  }

  properties: {
    replicaCount: 1
    partitionCount: 1
    hostingMode: 'Default'
    publicNetworkAccess: 'Enabled'
  }

  tags: {
    project: 'recall-rag'
    environment: environment
  }
}


// ------------------------------------------------------------
// Outputs
// ------------------------------------------------------------

output resourceGroupName string = resourceGroup().name
output foundryResourceName string = foundry.name
output foundryProjectName string = foundryProject.name

output foundryProjectEndpoint string = 'https://${foundry.name}.services.ai.azure.com/api/projects/${foundryProject.name}'

output foundryIqEndpoint string = 'https://${foundryIq.name}.search.windows.net'

output chatModelDeployment string = chatModel.name
output embeddingModelDeployment string = embeddingModel.name
