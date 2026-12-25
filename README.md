# Kargo hands-on lab

Learn [Kargo](https://kargo.io) by using it. One command starts a complete practice setup on your own computer: Kargo, Argo CD, a Git server, an image registry and a small example shop. You need no cloud account, no GitHub token and no paid service.

Each lesson has an article with the full explanation, in English and Japanese, on [naos.tech](https://naos.tech/insights#kubernetes).

![Architecture: ./lab publish pushes an image to the registry. Kargo finds it, commits the new tag to Git, and tells Argo CD to deploy it to staging or production.](architecture.svg)

## Start

Install [Docker](https://docs.docker.com/get-started/get-docker/), [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation), [kubectl](https://kubernetes.io/docs/tasks/tools/), [Helm](https://helm.sh/docs/intro/install/), Git, curl and openssl. Give Docker about 6 GB of memory. macOS and Linux work directly. On Windows, use WSL 2.

```sh
git clone https://github.com/Hanzomon-Inc/kargo-hands-on-lab.git
cd kargo-hands-on-lab
./lab up
source ./env.sh
```

The lab has its own Kubernetes settings in `.lab/`. It does not read or change your normal `kubectl` configuration.

| Open | Address | Sign in |
|---|---|---|
| Kargo | http://localhost:31081 | password `admin` |
| Argo CD | http://localhost:31080 | `admin` / `admin` |
| Git server | http://localhost:31082 | `lab` / `lab-password` |

## Lessons

Do them in order. Each one builds on the one before.

| | Lesson | What you will see | Article |
|---|---|---|---|
| 1 | [Your first promotion](lessons/01-first-promotion) | One version moves from staging to production | [Read](https://naos.tech/insights/kargo-local-lab) |
| 2 | [Block a broken release](lessons/02-block-a-broken-release) | A version that looks healthy fails a real test | [Read](https://naos.tech/insights/kargo-verification-tests) |
| 3 | [Approve production](lessons/03-approve-production) | Production waits for a merged pull request | [Read](https://naos.tech/insights/kargo-pull-request-approval) |
| 4 | [Roll back](lessons/04-roll-back) | Go back a version, and ship an urgent fix | [Read](https://naos.tech/insights/kargo-rollback-hotfix) |
| 5 | [Many services](lessons/05-many-services) | A second service without copying the steps | [Read](https://naos.tech/insights/kargo-multiple-services) |
| 6 | [Troubleshooting](lessons/06-troubleshooting) | Real error messages and what fixes them | [Read](https://naos.tech/insights/kargo-troubleshooting) |

## Commands

| Command | What it does |
|---|---|
| `./lab up` | Creates everything. Safe to run again |
| `./lab lesson 2` | Applies the files for a lesson |
| `./lab publish 1.1.0` | Builds and pushes a new version of the example shop |
| `./lab publish 1.2.0 --broken` | The same, with a bug that health checks miss |
| `./lab promote staging 1.1.0` | Moves a version into a Stage, and prints the `kargo` command it runs |
| `./lab status` | Shows which version runs where |
| `./lab down` | Deletes everything the lab created |

## Not for production

Passwords are fixed, the registry uses a self-signed certificate and Git has no HTTPS. The comments in [`platform/`](platform) say what to change. All ports listen on your own computer only.

## Versions

Tested with Kargo 1.12.10, Argo CD 3.6.7, Argo Rollouts 1.11.0 and cert-manager 1.22.0. [`tests/lessons.sh`](tests/lessons.sh) plays through every lesson and checks the results. It also needs `jq`.

Kargo is an open-source project by Akuity. This lab is an independent project by [NAOS](https://naos.tech), a brand of [Hanzomon Inc.](https://hanzomon.ai), and is not affiliated with Akuity. Found a problem? Please open an issue.
