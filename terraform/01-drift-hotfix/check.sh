#!/usr/bin/env bash
# Verifica: codice e realtà allineati, hotfix preservato, SEC-07 rispettata.
set -uo pipefail
cd "$(dirname "$0")"

region=$(terraform output -raw region)
sg=$(terraform output -raw security_group_id)
bucket=$(terraform output -raw bucket_name)
fail=0

# 1. Hotfix ancora presente?
hotfix=$(aws ec2 describe-security-groups --region "$region" --group-ids "$sg" \
  --query 'SecurityGroups[0].IpPermissions[?FromPort==`8080`].IpRanges[].CidrIp' --output text)
if [[ "$hotfix" == *"10.20.0.0/16"* ]]; then
  echo "PASS: l'hotfix è ancora attivo"
else
  echo "FAIL: il team applicativo segnala un nuovo disservizio. Cosa è sparito?"
  fail=1
fi

# 2. SEC-07
versioning=$(aws s3api get-bucket-versioning --region "$region" --bucket "$bucket" \
  --query Status --output text)
if [[ "$versioning" == "Enabled" ]]; then
  echo "PASS: SEC-07 rispettata"
else
  echo "FAIL: SEC-07 violata (versioning: $versioning)"
  fail=1
fi

# 3. Codice e realtà allineati?
terraform plan -detailed-exitcode -input=false -lock=false >/dev/null 2>&1
rc=$?
case $rc in
  0) echo "PASS: nessuna differenza tra codice e infrastruttura" ;;
  2) echo "FAIL: terraform plan mostra ancora differenze"; fail=1 ;;
  *) echo "FAIL: terraform plan è andato in errore"; fail=1 ;;
esac

if [[ $fail -eq 0 ]]; then
  echo "Scenario risolto. Ora completa il postmortem nel JOURNAL."
fi
exit $fail
