#!/usr/bin/env bash
# Verifica: ultimo run del workflow riuscito e trust policy non allargata.
set -uo pipefail
cd "$(dirname "$0")"
fail=0

# 1. Ultimo run del workflow
conclusion=$(gh run list --workflow lab-cicd-01-oidc.yml --limit 1 \
  --json conclusion --jq '.[0].conclusion' 2>/dev/null)
if [[ "$conclusion" == "success" ]]; then
  echo "PASS: ultimo run del workflow riuscito"
else
  echo "FAIL: ultimo run del workflow: '${conclusion:-nessun run}'"
  fail=1
fi

# 2. Trust policy ancora stretta
subs=$(aws iam get-role --role-name lab-cicd-01-pipeline \
  --query 'Role.AssumeRolePolicyDocument.Statement[].Condition.*."token.actions.githubusercontent.com:sub"' \
  --output json | jq -r '.. | strings')

if [[ -z "$subs" ]]; then
  echo "FAIL: nessuna condizione su 'sub': il ruolo è assumibile da QUALSIASI repo GitHub"
  fail=1
fi
while IFS= read -r s; do
  [[ -z "$s" ]] && continue
  if [[ "$s" == *"repo:*"* || "$s" == *"/*"* || "$s" == "*" || "$s" == *":*" ]]; then
    echo "FAIL: condizione 'sub' troppo larga: $s"
    fail=1
  else
    echo "PASS: condizione 'sub' specifica: $s"
  fi
done <<< "$subs"

if [[ $fail -eq 0 ]]; then
  echo "Scenario risolto. Ora completa il postmortem nel JOURNAL."
fi
exit $fail
