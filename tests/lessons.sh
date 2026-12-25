#!/usr/bin/env bash
# Plays through the lessons and checks what each one promises.
# Usage: ./lab up && tests/lessons.sh [first] [last]
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=../env.sh
. ./env.sh
first=${1:-1} last=${2:-6}

eventually() { # seconds, description, command...
  local end=$((SECONDS + $1)) what=$2
  shift 2
  until "$@" >/dev/null 2>&1; do
    if [ $SECONDS -ge $end ]; then
      echo "FAILED: $what" >&2
      kubectl -n shop get stages,promotions,freight,analysisruns >&2 || true
      kubectl -n shop get promotions -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.phase}{" "}{.status.message}{"\n"}{end}' >&2 || true
      for pod in $(kubectl -n shop get pods -o name | tail -3); do kubectl -n shop logs "$pod" >&2 || true; done
      exit 1
    fi
    sleep 2
  done
  echo "  ok: $what"
}
runs() { [ "$(kubectl get --raw "/api/v1/namespaces/shop-$1/services/$2:80/proxy/version")" = "$3" ]; }
freight() { # warehouse version -> freight name
  kubectl -n shop get freight -o json |
    jq -re --arg w "$1" --arg v "$2" '[.items[] | select(.origin.name == $w and .images[0].tag == $v)]
      | max_by(.metadata.creationTimestamp) | .metadata.name'
}
verified() { kubectl -n shop get freight "$(freight "$2" "$3")" -o json | jq -e --arg s "$1" '.status.verifiedIn[$s]'; }
failed_test() { kubectl -n shop get stage "$1" -o json | jq -e '.status.freightHistory[0].verificationHistory[0].phase == "Failed"'; }
promote() { ./lab promote "$1" "$3" "$2" >/dev/null; }
refused() { ! promote "$@" 2>/dev/null; }
git_api() { curl -fsS -u lab:lab-password -H 'Content-Type: application/json' "http://localhost:31082/api/v1/repos/lab/gitops/$1" "${@:2}"; }

lesson_1() {
  ./lab lesson 1 >/dev/null
  eventually 60 "Kargo finds orders 1.0.0" freight orders 1.0.0
  promote staging orders 1.0.0
  eventually 90 "staging runs 1.0.0" runs staging orders 1.0.0
  eventually 60 "1.0.0 is verified in staging" verified staging orders 1.0.0
  promote production orders 1.0.0
  eventually 90 "production runs 1.0.0" runs production orders 1.0.0
}
lesson_2() {
  ./lab lesson 2 >/dev/null
  ./lab publish 1.1.0
  eventually 120 "staging picks up 1.1.0 by itself" runs staging orders 1.1.0
  eventually 90 "1.1.0 passes the test" verified staging orders 1.1.0
  promote production orders 1.1.0
  eventually 90 "production runs 1.1.0" runs production orders 1.1.0
  ./lab publish 1.2.0 --broken
  eventually 120 "staging picks up the broken 1.2.0" runs staging orders 1.2.0
  eventually 90 "the test fails" failed_test staging
  eventually 5 "production refuses 1.2.0" refused production orders 1.2.0
  eventually 5 "production still runs 1.1.0" runs production orders 1.1.0
}
lesson_3() {
  local fixed=${LESSON_3_VERSION:-1.3.0}
  ./lab lesson 3 >/dev/null
  ./lab publish "$fixed"
  eventually 120 "staging runs $fixed" runs staging orders "$fixed"
  eventually 90 "$fixed passes the test" verified staging orders "$fixed"
  eventually 5 "production refuses $fixed before its waiting time is over" refused production orders "$fixed"
  eventually 120 "production accepts $fixed afterwards" promote production orders "$fixed"
  pr() { git_api 'pulls?state=open' | jq -re '.[0].number'; }
  eventually 90 "a pull request is open" pr
  eventually 5 "production still runs 1.1.0" runs production orders 1.1.0
  git_api "pulls/$(pr)/merge" -d '{"Do":"merge"}'
  eventually 120 "production runs $fixed after the merge" runs production orders "$fixed"
}
merge_pr() {
  local n
  n=$(git_api 'pulls?state=open' | jq -re '.[0].number') && git_api "pulls/$n/merge" -d '{"Do":"merge"}'
}
hold() { kubectl -n shop get stage staging -o json | jq -e '.status.autoPromotionHolds | length > 0'; }
no_hold() { ! hold; }
lesson_4() {
  # Going back: promote the older version again. This also pauses automatic updates.
  promote staging orders 1.1.0
  eventually 90 "staging goes back to 1.1.0" runs staging orders 1.1.0
  eventually 30 "Kargo records a hold" hold
  ./lab publish 1.4.0
  eventually 60 "Kargo finds 1.4.0" freight orders 1.4.0
  sleep 25
  eventually 1 "staging stays on 1.1.0" runs staging orders 1.1.0
  kargo promote --project shop --stage staging --warehouse orders >/dev/null
  eventually 90 "staging moves to 1.4.0 again" runs staging orders 1.4.0
  eventually 30 "the hold is gone" no_hold
  # 1.1.0 passed through staging before lesson 3 added the waiting time, so a person has to approve it.
  ./lab approve production 1.1.0 >/dev/null
  promote production orders 1.1.0
  eventually 90 "the rollback pull request is merged" merge_pr
  eventually 120 "production goes back to 1.1.0" runs production orders 1.1.0
  # Urgent fix: a person approves it for production without waiting for staging.
  eventually 90 "staging finished testing 1.4.0" verified staging orders 1.4.0
  ./lab publish 1.4.1
  eventually 60 "Kargo finds 1.4.1" freight orders 1.4.1
  eventually 5 "production refuses 1.4.1 at first" refused production orders 1.4.1
  ./lab approve production 1.4.1 >/dev/null
  promote production orders 1.4.1
  eventually 90 "the urgent pull request is merged" merge_pr
  eventually 120 "production runs 1.4.1" runs production orders 1.4.1
}
lesson_5() {
  ./lab lesson 5 >/dev/null
  eventually 120 "staging runs catalog 1.0.0" runs staging catalog 1.0.0
  eventually 90 "catalog 1.0.0 passes the shared test" verified catalog-staging catalog 1.0.0
  promote catalog-production catalog 1.0.0
  eventually 90 "production runs catalog 1.0.0" runs production catalog 1.0.0
  kubectl apply -f lessons/05-many-services/optional >/dev/null
  eventually 60 "no joint release while the versions differ" criteria_unmet
  ./lab publish 1.5.0
  ./lab publish 1.5.0 --app catalog
  eventually 90 "one joint release holds both images" joint 1.5.0
  kubectl delete -f lessons/05-many-services/optional >/dev/null
}
criteria_unmet() { kubectl -n shop get warehouse shop-release -o json | jq -e '.status.conditions[] | select(.type == "FreightCreationCriteriaSatisfied" and .status == "False")'; }
joint() { kubectl -n shop get freight -o json | jq -e --arg v "$1" '.items[] | select(.origin.name == "shop-release" and ([.images[].tag] == [$v, $v]))'; }
message() { # stage, expected text
  kubectl -n shop get promotions -o json | jq -re --arg s "$1" '.items[] | select(.spec.stage == $s) | .status.message' | tee ".lab/$1.txt" | grep -q "$2"
}
lesson_6() {
  ./lab lesson 6 >/dev/null
  sleep 10
  kubectl -n shop get warehouse trouble-no-match -o json | jq '.status | {conditions, discoveredArtifacts}' >.lab/no-match.txt
  eventually 5 "the Warehouse says that nothing matches" grep -q "No references discovered" .lab/no-match.txt
  promote trouble-credentials orders 1.4.1
  promote trouble-not-authorized orders 1.4.1
  eventually 60 "the push fails without a password" message trouble-credentials "could not read Username"
  eventually 60 "Argo CD update is refused" message trouble-not-authorized "authorized\|permit"
  kubectl delete -f lessons/06-troubleshooting >/dev/null
}
for n in 1 2 3 4 5 6; do
  [ "$n" -ge "$first" ] && [ "$n" -le "$last" ] || continue
  declare -F "lesson_$n" >/dev/null || continue
  echo "Lesson $n"
  "lesson_$n"
done
echo "All checks passed"
