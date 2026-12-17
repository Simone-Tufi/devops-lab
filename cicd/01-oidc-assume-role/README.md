# Scenario cicd-01 — La pipeline non entra in AWS

**Livello:** L3 · **Costo:** ~0 $ (OIDC provider e ruolo IAM sono gratuiti)

## Il ticket

> **INC-2231** · Priorità: alta
>
> Abbiamo tolto le access key statiche dai secret di GitHub e siamo passati a OIDC, come da best practice.
> Da allora il workflow `lab-cicd-01` fallisce al primo step AWS. Il ruolo IAM esiste, l'OIDC provider esiste.
> "Ho seguito la documentazione alla lettera."

## Setup (una volta)

Richiede che questo lab sia un repository su GitHub.

1. Crea OIDC provider e ruolo:

   ```bash
   terraform init
   terraform apply -var 'github_owner=<tuo-utente>' -var 'github_repo=<nome-repo>'
   ```

   Se l'apply fallisce con `EntityAlreadyExists` sull'OIDC provider (ne esiste già uno nell'account),
   aggiungi `-var 'create_oidc_provider=false'`.

2. Imposta le variabili del repository (non sono segreti):

   ```bash
   gh variable set LAB_CICD01_ROLE_ARN --body "$(terraform output -raw role_arn)"
   gh variable set LAB_AWS_REGION --body "$(terraform output -raw region)"
   ```

3. Fai push del repo (il workflow è in `.github/workflows/lab-cicd-01-oidc.yml`) e lancialo:

   ```bash
   gh workflow run lab-cicd-01-oidc.yml --ref main
   gh run watch
   ```

> Il workflow usa un *environment* GitHub. Sui repo **privati** con piano Free gli environment
> potrebbero non essere disponibili: usa un repo pubblico (non contiene segreti).

## Obiettivo

1. Il workflow deve completare `aws sts get-caller-identity` con il ruolo del lab.
2. Il fix deve essere **minimo**: il ruolo deve restare utilizzabile **solo** da questo repo e da questo contesto.
   Una trust policy con `repo:*` o `sub` con wildcard troppo larghe è un fallimento, anche se funziona.
3. `./check.sh` deve passare.
4. Il JOURNAL deve spiegare **ogni** errore che hai incontrato. Potrebbero non essere tutti uguali.

## Pulizia

```bash
terraform destroy -var 'github_owner=<tuo-utente>' -var 'github_repo=<nome-repo>'
gh variable delete LAB_CICD01_ROLE_ARN
```
