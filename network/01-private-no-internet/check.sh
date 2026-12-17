#!/usr/bin/env bash
# Verifica: l'istanza probe in subnet privata raggiunge internet e non ha IP pubblico.
set -euo pipefail
cd "$(dirname "$0")"

region=$(terraform output -raw region)
id=$(terraform output -raw probe_instance_id)

public_ip=$(aws ec2 describe-instances --region "$region" --instance-ids "$id" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
if [[ "$public_ip" != "None" ]]; then
  echo "FAIL: l'istanza ha un IP pubblico ($public_ip). Deve restare privata."
  exit 1
fi

last=$(aws ec2 get-console-output --region "$region" --instance-id "$id" --latest \
  --query Output --output text 2>/dev/null | grep LAB_PROBE | tail -1 || true)

if [[ -z "$last" ]]; then
  echo "ATTESA: ancora nessuna riga LAB_PROBE in console. Riprova tra 1-2 minuti."
  exit 2
fi

echo "Ultima rilevazione: $last"
if [[ "$last" == *"internet=OK"* ]]; then
  echo "PASS: l'istanza privata esce su internet."
else
  echo "FAIL: ancora nessuna uscita internet."
  echo "      (la console può essere in ritardo di 1-2 minuti dopo il fix)"
  exit 1
fi
