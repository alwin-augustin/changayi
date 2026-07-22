# Deployment Pipeline Diagram

CI/CD deployment flow: developer workflow → CircleCI → Azure Container Registry → staged deployments via Azure Pipelines, with secrets injected from Azure Key Vault.

```mermaid
flowchart LR
    subgraph dev["🧑‍💻 Development"]
        direction LR
        developer([Developer]) --> feature[Feature Branch] --> pr[Pull Request] --> main[main]
    end

    subgraph ci["🔁 CircleCI"]
        direction LR
        checkout[Checkout] --> test[Tests & Lint] --> build[Build Docker Image]
    end

    subgraph registry["📦 Azure Container Registry"]
        image[("backend:sha-abc123")]
    end

    subgraph vault["🔐 Azure Key Vault"]
        secrets[("Secrets")]
    end

    subgraph pipelines["🚀 Azure Pipelines"]
        direction TB
        subgraph envTest["Test Environment"]
            direction LR
            testDeploy[Deploy Test] --> testMigration[(Run Migration)] --> smoke[Smoke Tests]
        end

        promote{{Promote}}

        subgraph envStage["Staging Environment"]
            direction LR
            stageDeploy[Deploy Staging] --> stageMigration[(Run Migration)] --> integration[Integration Tests]
        end

        approval{{Manual Approval}}

        subgraph envProd["Production Environment"]
            direction LR
            prodDeploy[Deploy Production] --> prodMigration[(Run Migration)] --> health[Health Checks]
        end

        smoke --> promote --> stageDeploy
        integration --> approval --> prodDeploy
    end

    main --> checkout
    build -- push image --> image
    image -- pull image --> testDeploy

    secrets -. inject .-> testDeploy
    secrets -. inject .-> stageDeploy
    secrets -. inject .-> prodDeploy

    classDef gate fill:#f9e79f,stroke:#b7950b,color:#1c1c1c
    class promote,approval gate
    classDef store fill:#d6eaf8,stroke:#2874a6,color:#1c1c1c
    class image,secrets,testMigration,stageMigration,prodMigration store
```

## Legend

| Shape | Meaning |
| --- | --- |
| Rectangle | Pipeline step / service |
| Cylinder | Data store (registry image, secrets, DB migration) |
| Hexagon (yellow) | Gate — automatic promotion or manual approval |
| Dashed arrow | Secret injection at deploy time |
