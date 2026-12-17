# Soluzione cicd-01

> Spoiler. Aprila solo dopo aver compilato il JOURNAL.

Ci sono **due guasti in sequenza**: il secondo si vede solo dopo aver corretto il primo.

## Guasto 1: manca `id-token: write`

```yaml
permissions:
  contents: read
```

Dichiarando un blocco `permissions`, tutti i permessi non elencati diventano `none`, compreso `id-token`.
Il job non può chiedere il token OIDC a GitHub, quindi l'action non ha credenziali da presentare.
L'errore parla di "credentials could not be loaded", non di OIDC: il messaggio descrive dove è esploso,
non la causa. In CloudTrail **nessun** evento: la richiesta non è mai arrivata ad AWS.

Fix:

```yaml
permissions:
  contents: read
  id-token: write
```

## Guasto 2: `sub` non corrisponde alla trust policy

Trust policy: `repo:OWNER/REPO:ref:refs/heads/main`

Il job usa `environment: lab`. Quando un job ha un environment, GitHub imposta:

```
sub = repo:OWNER/REPO:environment:lab
```

Il valore non contiene più il ref. La condizione fallisce: `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

Fix consigliato (trust policy):

```hcl
values = ["repo:${var.github_owner}/${var.github_repo}:environment:lab"]
```

## Quale fix è più sicuro?

- **Togliere `environment: lab` dal workflow**: funziona, ma perdi le protezioni dell'environment
  (approvazioni, branch consentiti, secret dedicati).
- **Trust su `environment:lab`** (consigliato): il ruolo è assumibile solo dai job che usano quell'environment.
  Sull'environment puoi limitare i branch con le *deployment branch rules*: la protezione del branch si sposta
  dalla trust policy a GitHub.
- **Sbagliato**: `repo:OWNER/REPO:*`. Funziona, ma qualsiasi branch, PR o workflow del repo potrebbe assumere il ruolo.

## Causa vera

- La documentazione seguita usava un esempio senza environment, poi l'environment è stato aggiunto al workflow
  senza capire che cambia il `sub`.
- Nessun modo di vedere i claim reali durante il debug.

## Prevenzione

1. Template di trust policy con commento esplicito sul formato di `sub` per ogni contesto.
2. Ruoli diversi per contesti diversi: es. `plan` per le PR (sola lettura) e `apply` per l'environment `prod`.
3. Checklist OIDC: `id-token: write`, `aud`, `sub` coerente con il trigger e l'environment.
4. Lint dei workflow in CI (`actionlint`) e IAM Access Analyzer sulle trust policy.
