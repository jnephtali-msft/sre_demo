// Bicep template for sre-demo-app on Azure Container Apps
// Deployed by .github/workflows/deploy.yml

@description('Container Apps environment name')
param environmentName string = 'sre-demo-cae'

@description('Container App name')
param appName string = 'sre-demo-app'

@description('Container image to deploy')
param image string = 'ghcr.io/jnephtali-msft/sre_demo:latest'

@description('Revision suffix (typically the short git SHA)')
param revisionSuffix string

@description('Azure region')
param location string = resourceGroup().location

@description('Container registry server (e.g. ghcr.io)')
param registryServer string = 'ghcr.io'

@description('Registry username for pulling the image')
param registryUsername string = ''

@description('Registry password / token for pulling the image. Leave empty for public images.')
@secure()
param registryPassword string = ''

var useRegistryAuth = !empty(registryPassword)

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: environmentName
}

resource containerApp 'Microsoft.App/containerApps@2024-03-01' = {
  name: appName
  location: location
  properties: {
    managedEnvironmentId: environment.id
    configuration: {
      activeRevisionsMode: 'Multiple'
      secrets: useRegistryAuth ? [
        {
          name: 'registry-password'
          value: registryPassword
        }
      ] : []
      registries: useRegistryAuth ? [
        {
          server: registryServer
          username: registryUsername
          passwordSecretRef: 'registry-password'
        }
      ] : []
      ingress: {
        external: true
        targetPort: 8080
        traffic: [
          {
            revisionName: '${appName}--${revisionSuffix}'
            weight: 100
          }
        ]
      }
    }
    template: {
      revisionSuffix: revisionSuffix
      containers: [
        {
          name: appName
          image: image
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          probes: [
            {
              type: 'Liveness'
              httpGet: { path: '/healthz', port: 8080 }
              initialDelaySeconds: 5
              periodSeconds: 10
            }
            {
              type: 'Readiness'
              httpGet: { path: '/readyz', port: 8080 }
              initialDelaySeconds: 3
              periodSeconds: 5
            }
          ]
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
      }
    }
  }
}

output appFqdn string = containerApp.properties.configuration.ingress.fqdn
