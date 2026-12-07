targetScope = 'resourceGroup'

// ------------------------------------------------------------
// Parameters
// ------------------------------------------------------------
param foundryName string
param storageAccountName string

@description('Foundry IQのマネージドIDのPrincipal ID')
param searchPrincipalId string

@description('Azure RBACのロール定義ID')
param roles object


// ------------------------------------------------------------
// Existing Resources
// ------------------------------------------------------------
resource foundry 'Microsoft.CognitiveServices/accounts@2025-06-01' existing = {
  name: foundryName
}

resource storage 'Microsoft.Storage/storageAccounts@2024-01-01' existing = {
  name: storageAccountName
}


// ------------------------------------------------------------
// Foundry IQ -> Blob Storage
// ------------------------------------------------------------
resource searchReadsBlob 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: storage
  name: guid(storage.id, searchPrincipalId, roles.storageBlobDataReader)

  properties: {
    principalId: searchPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      roles.storageBlobDataReader
    )
  }
}


// ------------------------------------------------------------
// Foundry IQ -> Microsoft Foundry
// ------------------------------------------------------------
resource searchCogServicesUser 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: foundry
  name: guid(foundry.id, searchPrincipalId, roles.cognitiveServicesUser)

  properties: {
    principalId: searchPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      roles.cognitiveServicesUser
    )
  }
}


// ------------------------------------------------------------
// Foundry IQ -> Azure OpenAI
// ------------------------------------------------------------
resource searchOpenAIUser 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: foundry
  name: guid(foundry.id, searchPrincipalId, roles.cognitiveServicesOpenAIUser)

  properties: {
    principalId: searchPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      roles.cognitiveServicesOpenAIUser
    )
  }
}
