# 3. Approve production

Production now needs a merged pull request, and a version must spend one minute in staging first.

```sh
./lab lesson 3                       # also gives Kargo an access token for pull requests
./lab publish 1.3.0                  # wait about 30 seconds
./lab promote production 1.3.0       # refused during the first minute, then accepted
```

Open http://localhost:31082/lab/gitops/pulls, sign in with `lab` / `lab-password`, read the change and merge it. Then run `./lab status`. Kargo checks for the merge every 10 seconds.

Full explanation: https://naos.tech/insights/kargo-pull-request-approval
