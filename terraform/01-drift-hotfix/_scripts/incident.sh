#!/usr/bin/env bash
# Simula le modifiche manuali fatte dall'on-call durante la notte.
# Il contenuto è codificato apposta: decodificarlo equivale a leggere la soluzione.
set -euo pipefail
cd "$(dirname "$0")/.."

REGION=$(terraform output -raw region)
SG=$(terraform output -raw security_group_id)
BUCKET=$(terraform output -raw bucket_name)
export REGION SG BUCKET

payload='YXdzIGVjMiBhdXRob3JpemUtc2VjdXJpdHktZ3JvdXAtaW5ncmVzcyAtLXJlZ2lvbiAiJFJFR0lPTiIgLS1ncm91cC1pZCAiJFNHIiBcCiAgLS1pcC1wZXJtaXNzaW9ucyAnW3siSXBQcm90b2NvbCI6InRjcCIsIkZyb21Qb3J0Ijo4MDgwLCJUb1BvcnQiOjgwODAsIklwUmFuZ2VzIjpbeyJDaWRySXAiOiIxMC4yMC4wLjAvMTYiLCJEZXNjcmlwdGlvbiI6IklOQy00NzExIGludGVybmFsIExCIGhlYWx0aCBjaGVjayJ9XX1dJyA+L2Rldi9udWxsIDI+JjEgfHwgdHJ1ZQphd3MgZWMyIGNyZWF0ZS10YWdzIC0tcmVnaW9uICIkUkVHSU9OIiAtLXJlc291cmNlcyAiJFNHIiAtLXRhZ3MgS2V5PUhvdGZpeFRpY2tldCxWYWx1ZT1JTkMtNDcxMQphd3MgczNhcGkgcHV0LWJ1Y2tldC12ZXJzaW9uaW5nIC0tcmVnaW9uICIkUkVHSU9OIiAtLWJ1Y2tldCAiJEJVQ0tFVCIgLS12ZXJzaW9uaW5nLWNvbmZpZ3VyYXRpb24gU3RhdHVzPVN1c3BlbmRlZAo='

bash -c "$(echo "$payload" | base64 -d)"

echo "Notte trascorsa. Ora sei di turno tu: apri il ticket nel README."
