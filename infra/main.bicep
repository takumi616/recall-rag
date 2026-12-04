targetScope = 'subscription'

@description('Resource group name')
param resourceGroupName string

@description('Azure region for the resources')
param location string

@description('Deployment environment')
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
// Resource Group
// ------------------------------------------------------------

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: resourceGroupName
  location: location

  tags: {
    project: 'recall-rag'
    environment: environment
  }
}

module resources './modules/resources.bicep' = {
  name: 'deploy-recall-rag-resources'

  scope: rg

  params: {
    location: location
    environment: environment
    foundryName: foundryName
    chatModelName: chatModelName
    chatModelVersion: chatModelVersion
    chatDeploymentName: chatDeploymentName
    embeddingModelName: embeddingModelName
    embeddingModelVersion: embeddingModelVersion
    embeddingDeploymentName: embeddingDeploymentName
    projectName: projectName
    foundryIqName: foundryIqName
  }
}
