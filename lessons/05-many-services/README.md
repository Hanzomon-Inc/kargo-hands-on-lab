# 5. Many services

A second service, `catalog`, uses the same release steps without copying them.

```sh
./lab lesson 5                       # staging picks up catalog 1.0.0 by itself
./lab status
./lab promote catalog-production 1.0.0 catalog
```

| File | Job |
|---|---|
| `promotion-task.yaml` | The release steps, written once |
| `smoke-test.yaml` | One test for every service |
| `catalog.yaml` | All that a new service needs |
| `automatic-staging.yaml` | Every Stage ending in `staging` updates itself |

Two services that must always move together:

```sh
kubectl apply -f lessons/05-many-services/optional
./lab publish 1.5.0
./lab publish 1.5.0 --app catalog    # only now does Kargo create one joint release
kubectl -n shop get freight
```

Full explanation: https://naos.tech/insights/kargo-multiple-services
