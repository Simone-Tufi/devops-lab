# DevOps Lab — Troubleshooting con pensiero critico

Laboratorio a scenari **break-fix** su AWS: ogni scenario contiene infrastruttura **già rotta di proposito**.
Tu ricevi solo il sintomo (un "ticket") e devi trovare la causa con un metodo basato su ipotesi ed evidenze.

> Prima di iniziare leggi [METHOD.md](METHOD.md). È la parte più importante del lab.

## Scenari

| # | Area | Scenario | Livello | Costo indicativo |
|---|------|----------|---------|------------------|
| 1 | Rete | [network/01-private-no-internet](network/01-private-no-internet/) | L2 | ~0,06 $/ora (NAT Gateway + EC2) |
| 2 | Terraform | [terraform/01-drift-hotfix](terraform/01-drift-hotfix/) | L2-L3 | ~0 $ |
| 3 | CI/CD | [cicd/01-oidc-assume-role](cicd/01-oidc-assume-role/) | L3 | ~0 $ |

Livelli:
- **L1**: un guasto, messaggio d'errore chiaro.
- **L2**: un guasto, il messaggio d'errore porta fuori strada.
- **L3**: più guasti che interagiscono, oppure decisioni non solo tecniche.

## Struttura di ogni scenario

```
README.md     il ticket: sintomo, vincoli, obiettivo
*.tf          infrastruttura (contiene il guasto)
check.sh      verifica se hai risolto
hints/        aiuti graduali: 1 → 2 → 3, aprili solo quando sei bloccato
_solution/    soluzione e postmortem. NON aprirla prima di aver chiuso il JOURNAL
```

## Regole del gioco

1. **Parti dall'evidenza in AWS** (console, CLI, log), non dalla lettura del codice. Il codice lo leggi per confermare un'ipotesi, non per cercare il bug a occhio.
2. Copia [JOURNAL-TEMPLATE.md](JOURNAL-TEMPLATE.md) nella cartella dello scenario come `JOURNAL.md` e compilalo **mentre** lavori.
3. Nessuna modifica senza un'ipotesi scritta.
4. Hint solo dopo almeno 20 minuti di blocco reale.
5. Lo scenario è chiuso quando `check.sh` passa **e** il JOURNAL ha causa vera e prevenzione.

## Prerequisiti

- Account AWS **dedicato al lab** (mai produzione), con CLI configurata: `aws sts get-caller-identity`
- Terraform >= 1.6
- AWS CLI v2, `jq`
- Per lo scenario CI/CD: repo su GitHub e `gh` CLI autenticata

## Costi: obbligatorio prima di iniziare

1. Crea l'allarme budget: [00-bootstrap/budget](00-bootstrap/budget/)
2. A fine sessione: `terraform destroy` nello scenario
3. Controlla che non sia rimasto niente: `./scripts/find-lab-resources.sh`

Tutte le risorse hanno il tag `Project=devops-lab`.
