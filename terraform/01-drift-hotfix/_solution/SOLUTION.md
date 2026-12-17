# Soluzione tf-01

> Spoiler. Aprila solo dopo aver compilato il JOURNAL.

## Cosa ha fatto l'on-call

| Modifica | Prova | Decisione |
|---|---|---|
| Regola SG `tcp/8080` da `10.20.0.0/16`, description `INC-4711 internal LB health check` | CloudTrail `AuthorizeSecurityGroupIngress` | **Portare nel codice**: serve all'hotfix |
| Tag `HotfixTicket=INC-4711` sul SG | CloudTrail `CreateTags` | A scelta: tenerlo (tracciabilità) o rimuoverlo. Va motivato |
| Versioning del bucket → `Suspended` | CloudTrail `PutBucketVersioning` | **Annullare**: viola SEC-07, non è legato all'hotfix |

## Fix

```hcl
resource "aws_security_group" "app" {
  # ...
  ingress {
    description = "INC-4711 internal LB health check"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/16"]
  }

  tags = {
    Name         = "${local.name}-app"
    HotfixTicket = "INC-4711" # opzionale
  }
}
```

Il versioning è già `Enabled` nel codice: l'`apply` lo riattiva.
Il plan finale deve contenere **solo** la riattivazione del versioning (e l'eventuale rimozione del tag).

## Perché "facciamo `terraform apply`" era sbagliato

L'apply avrebbe rimosso la regola 8080: health check dell'LB interno in errore, servizio giù di nuovo.
Terraform fa convergere la realtà al codice **senza sapere perché** la realtà è diversa.
Il plan va letto riga per riga, ogni riga è una decisione.

## Lezione nascosta: inline vs risorse separate

Qui le regole sono blocchi `ingress` **dentro** `aws_security_group`, quindi Terraform gestisce
l'intero set di regole e vede quelle in più.

Con risorse separate (`aws_vpc_security_group_ingress_rule`) Terraform gestisce **solo** le regole che conosce:
una regola aggiunta a mano sarebbe **invisibile** al plan. Niente drift segnalato, e la porta resta aperta
per sempre senza che nessuno lo sappia. Entrambi gli approcci sono validi, ma devi sapere cosa vedi e cosa no.

## Causa vera

- Processo di emergenza (break-glass) senza obbligo di riportare la modifica nel codice entro X ore.
- L'on-call ha toccato anche qualcosa non necessario all'hotfix (il versioning), probabilmente per debug,
  e non l'ha ripristinato.

## Prevenzione

1. **Drift detection programmata**: workflow schedulato con `terraform plan -detailed-exitcode`
   (exit 2 = drift → alert).
2. **Processo break-glass**: ogni modifica manuale apre automaticamente una PR o un ticket da chiudere.
3. **Guardrail**: AWS Config rule `s3-bucket-versioning-enabled`, oppure una SCP che nega
   `s3:PutBucketVersioning` fuori dal ruolo della pipeline.
4. **Permessi**: in produzione la console in sola lettura e le modifiche solo dalla pipeline.
