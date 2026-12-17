# Scenario net-01 — Il batch notturno non scarica più niente

**Livello:** L2 · **Costo:** ~0,06 $/ora (NAT Gateway + EC2 t3.micro). Distruggi a fine sessione.

## Il ticket

> **INC-2207** · Priorità: alta
>
> Il nuovo ambiente del batch è stato creato con Terraform ieri. L'istanza parte, ma non riesce a raggiungere
> nessun servizio esterno (download pacchetti, API di terze parti). Il collega che l'ha scritto dice:
> "Ho messo NAT Gateway e rotte, il NAT risulta *Available*, i Security Group sono a posto. Deve essere AWS."
>
> L'istanza è in subnet privata e **deve restarci**: niente IP pubblico.

## Setup

```bash
terraform init
terraform apply
```

Attendi 2-3 minuti dopo l'apply. L'istanza `probe` scrive ogni 30 secondi sulla console seriale una riga così:

```
LAB_PROBE 10:41:07 dns=OK internet=FAIL
```

Per leggerla:

```bash
aws ec2 get-console-output --instance-id "$(terraform output -raw probe_instance_id)" \
  --latest --query Output --output text | grep LAB_PROBE | tail -5
```

Nota: non hai SSH né Session Manager. Session Manager richiederebbe anch'esso l'uscita verso internet
(o VPC endpoint), che è proprio ciò che non funziona. Lavori solo con console AWS e CLI.

## Obiettivo

1. Trova la causa partendo dalle evidenze in AWS (route table, NAT, subnet), non leggendo il `.tf`.
2. Correggi **il codice Terraform** (non la console) e applica.
3. `./check.sh` deve passare.
4. JOURNAL con postmortem: come avresti potuto impedire questo errore nel codice?

## Vincoli

- L'istanza resta in subnet privata, senza IP pubblico.
- Niente modifiche manuali in console: il fix va nel codice.

## Pulizia

```bash
terraform destroy
```
