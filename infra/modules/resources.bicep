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

@description('Chat model capacity (1 = 1K TPM)')
param chatCapacity int

@description('Embedding model name')
param embeddingModelName string

@description('Embedding model version')
param embeddingModelVersion string

@description('Embedding model deployment name')
param embeddingDeploymentName string

@description('Embedding model capacity (1 = 1K TPM)')
param embeddingCapacity int

@description('Microsoft Foundry project name')
param projectName string

@description('Foundry IQ service name')
param foundryIqName string

@description('Storage account name (3-24 chars, lowercase letters/digits, globally unique)')
param storageAccountName string

@description('Blob container name')
param notesContainerName string

@description('Object ID of the user running provisioning scripts. Empty to skip. (az ad signed-in-user show --query id -o tsv)')
param principalId string = ''


var roles = {
  storageBlobDataReader: '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1'
  storageBlobDataContributor: 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
  cognitiveServicesUser: 'a97b65f3-24c7-4388-baec-2e87135dc908'
  cognitiveServicesOpenAIUser: '5e0bd9bd-7b93-4f28-af87-19fc36ad61bd'
  foundryUser: '53ca6127-db72-4b80-b1b0-d745d6d5456d'
  searchServiceContributor: '7ca78c08-252a-4471-8644-bb5ff32d4ba0'
  searchIndexDataContributor: '8ebe5a00-799e-43f5-93ac-243d3dce84a7'
}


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
// Chat Model: gpt-4.1-mini
// ------------------------------------------------------------
resource chatModel 'Microsoft.CognitiveServices/accounts/deployments@2025-06-01' = {
  parent: foundry
  name: chatDeploymentName

  sku: {
    name: 'GlobalStandard'
    capacity: chatCapacity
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
    capacity: embeddingCapacity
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
    name: 'basic'
  }

  identity: {
    type: 'SystemAssigned'
  }

  properties: {
    replicaCount: 1
    partitionCount: 1
    hostingMode: 'Default'
    publicNetworkAccess: 'Enabled'
    semanticSearch: 'free' 
    authOptions: {
      aadOrApiKey: {
        aadAuthFailureMode: 'http401WithBearerChallenge' // RBACを有効化
      }
    }
  }

  tags: {
    project: 'recall-rag'
    environment: environment
  }
}


// ------------------------------------------------------------
// Blob Storage (Account / Service / Container)
// ------------------------------------------------------------
resource storage 'Microsoft.Storage/storageAccounts@2024-01-01' = {
  name: storageAccountName
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
  tags: {
    project: 'recall-rag'
    environment: environment
  }
}

resource blobServices 'Microsoft.Storage/storageAccounts/blobServices@2024-01-01' = {
  parent: storage
  name: 'default'

}

resource blobContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' = {
  parent: blobServices
  name: notesContainerName

}

// ------------------------------------------------------------
// User Role Assignments
// ------------------------------------------------------------
resource userStorage 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(principalId)) {
  scope: storage
  name: guid(storage.id, principalId, roles.storageBlobDataContributor)
  properties: {
    principalId: principalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.storageBlobDataContributor)
  }
}

resource userSearchService 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(principalId)) {
  scope: foundryIq
  name: guid(foundryIq.id, principalId, roles.searchServiceContributor)
  properties: {
    principalId: principalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.searchServiceContributor)
  }
}

resource userSearchData 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(principalId)) {
  scope: foundryIq
  name: guid(foundryIq.id, principalId, roles.searchIndexDataContributor)
  properties: {
    principalId: principalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.searchIndexDataContributor)
  }
}

resource userFoundry 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(principalId)) {
  scope: foundry
  name: guid(foundry.id, principalId, roles.foundryUser)
  properties: {
    principalId: principalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.foundryUser)
  }
}


// ------------------------------------------------------------
// Foundry IQ Managed Identity RBAC
// ------------------------------------------------------------
module searchIdentityRbac './rbac.bicep' = {
  name: 'deploy-search-identity-rbac'

  params: {
    foundryName: foundry.name
    storageAccountName: storage.name
    searchPrincipalId: foundryIq.identity.principalId
    roles: roles
  }
}


// ------------------------------------------------------------
// Outputs
// ------------------------------------------------------------
output resourceGroupName string = resourceGroup().name
output foundryResourceName string = foundry.name
output foundryResourceId string = foundry.id
output foundryProjectName string = foundryProject.name

output foundryProjectEndpoint string = 'https://${foundry.name}.services.ai.azure.com/api/projects/${foundryProject.name}'
output foundryOpenAIEndpoint string = 'https://${foundry.name}.openai.azure.com'
output chatModelDeployment string = chatModel.name
output chatModelName string = chatModelName
output embeddingModelDeployment string = embeddingModel.name
output embeddingModelName string = embeddingModelName
output foundryIqEndpoint string = 'https://${foundryIq.name}.search.windows.net'
output storageAccountUrl string = storage.properties.primaryEndpoints.blob
output storageResourceId string = storage.id
output notesContainerName string = notesContainerName



