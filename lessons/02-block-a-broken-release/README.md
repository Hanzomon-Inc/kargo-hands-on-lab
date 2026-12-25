# 2. Block a broken release

New versions go to staging by themselves. A test decides whether production may have them.

```sh
./lab lesson 2
./lab publish 1.1.0                  # wait about 30 seconds
./lab status
./lab promote production 1.1.0

./lab publish 1.2.0 --broken         # starts normally, but has no orders page
kubectl -n shop get stage staging    # the test fails
./lab promote production 1.2.0       # refused
```

Read the output of the last test:

```sh
kubectl -n shop logs "$(kubectl -n shop get pods --sort-by=.metadata.creationTimestamp -o name | tail -1)"
```

Look at the loop in `smoke-test.yaml`. It waits until the new version answers. Without it, the old Pod can answer during the update and the broken version passes.

Full explanation: https://naos.tech/insights/kargo-verification-tests
