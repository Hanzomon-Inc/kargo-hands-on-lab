# 1. Your first promotion

Move one version from staging to production. Kargo changes Git, and Argo CD deploys.

```sh
./lab lesson 1
./lab promote staging 1.0.0
./lab status
./lab promote production 1.0.0
```

You should see `staging orders 1.0.0`, then the same for production. The commits are at http://localhost:31082/lab/gitops/commits/branch/main.

| File | Job |
|---|---|
| `project.yaml` | Creates the Project and its namespace |
| `git-credentials.yaml` | Lets Kargo push to Git |
| `warehouse.yaml` | Watches the registry for new images |
| `stages.yaml` | Staging, production and the steps for each |
| `argocd-apps.yaml` | What Argo CD deploys, and which Stage may update it |

Try this: in a fresh lab, promote to production first. Kargo refuses.

Full explanation: https://naos.tech/insights/kargo-local-lab
