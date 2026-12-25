# 4. Roll back

There are no files to apply. A rollback is a promotion of an older version.

```sh
./lab promote staging 1.1.0          # staging goes back
./lab publish 1.4.0                  # staging stays on 1.1.0, because Kargo now holds it
kubectl -n shop get stage staging -o jsonpath='{.status.autoPromotionHolds}'
./lab promote staging 1.4.0          # moves forward and removes the hold
```

Production, where an older version may no longer meet the rules:

```sh
./lab approve production 1.1.0       # a person takes responsibility
./lab promote production 1.1.0       # then merge the pull request
```

An urgent fix that cannot wait for staging:

```sh
./lab publish 1.4.1
./lab approve production 1.4.1
./lab promote production 1.4.1       # then merge the pull request
```

Full explanation: https://naos.tech/insights/kargo-rollback-hotfix
