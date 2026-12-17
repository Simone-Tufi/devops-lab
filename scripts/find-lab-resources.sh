#!/usr/bin/env bash
# Elenca le risorse con tag Project=devops-lab ancora presenti nella regione.
# Uso: ./scripts/find-lab-resources.sh [regione]
set -euo pipefail

region="${1:-${AWS_REGION:-us-east-1}}"

echo "Risorse con tag Project=devops-lab in ${region}:"
aws resourcegroupstaggingapi get-resources \
  --region "$region" \
  --tag-filters Key=Project,Values=devops-lab \
  --query 'ResourceTagMappingList[].[ResourceARN, Tags[?Key==`Scenario`].Value | [0]]' \
  --output table

echo
echo "NAT Gateway attivi (costano anche se inutilizzati):"
aws ec2 describe-nat-gateways \
  --region "$region" \
  --filter Name=state,Values=available,pending \
  --query 'NatGateways[].[NatGatewayId, SubnetId, State]' \
  --output table

echo
echo "Nota: l'API di tagging può mostrare per qualche minuto risorse già cancellate."
