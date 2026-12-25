# 6. Troubleshooting

Three setups that are wrong on purpose. Find each problem before you read the file.

```sh
./lab lesson 6
kubectl -n shop get warehouse trouble-no-match -o jsonpath='{.status.conditions[*].message}'
./lab promote trouble-credentials 1.0.0
./lab promote trouble-not-authorized 1.0.0
kubectl -n shop get promotions -o custom-columns=STAGE:.spec.stage,PHASE:.status.phase,MESSAGE:.status.message
```

Clean up with `kubectl delete -f lessons/06-troubleshooting`.

Full explanation: https://naos.tech/insights/kargo-troubleshooting
