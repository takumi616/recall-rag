using './main.bicep'

param resourceGroupName = 'rg-recall-rag-jpe'

param location = 'japaneast'

param environment = 'dev'

param foundryName = 'recall-rag-foundry'

param chatModelName = 'gpt-4.1-mini'

param chatModelVersion = '2025-04-14'

param chatDeploymentName = 'gpt-4.1-mini'

param chatCapacity = 30

param embeddingModelName = 'text-embedding-3-small'

param embeddingModelVersion = '1'

param embeddingDeploymentName = 'text-embedding-3-small'

param embeddingCapacity = 50

param projectName = 'recall-rag'

param foundryIqName = 'recall-rag-foundry-iq'

param storageAccountName = 'strecallragdevjpe'

param notesContainerName = 'notes'
