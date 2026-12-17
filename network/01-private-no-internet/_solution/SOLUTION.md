# Soluzione net-01

> Spoiler. Aprila solo dopo aver compilato il JOURNAL.

## Causa immediata

Il NAT Gateway è stato creato nella subnet **privata** (`app`) invece che in quella pubblica (`edge`):

```hcl
subnet_id = aws_subnet.this["app"].id   # sbagliato
subnet_id = aws_subnet.this["edge"].id  # corretto
```

Percorso del pacchetto:

1. istanza (app) → route table `private` → `0.0.0.0/0 → NAT` ✅
2. NAT (vive in app) → route table `private` → `0.0.0.0/0 → NAT` stesso ❌

Il NAT non ha nessuna rotta verso l'Internet Gateway: il traffico non esce mai.
Il DNS funziona perché il resolver della VPC (`.2`) è interno e non richiede uscita su internet.

## Fix

Cambia `subnet_id` del NAT su `edge` e `terraform apply`. Terraform **sostituisce** il NAT
(il `subnet_id` non si può modificare in place) e quindi aggiorna la rotta della route table privata.
Durante la sostituzione c'è un breve disservizio: in produzione è un cambio da pianificare.

## Causa vera

- Nessun vincolo nel codice che impedisca di mettere il NAT in una subnet non pubblica.
- Fiducia nello **stato** della risorsa (*Available*) invece che nella verifica del **percorso**.
- Nessun test di connettività dopo il deploy.

## Prevenzione

1. **Vincolo nel codice** con una `precondition`:

   ```hcl
   locals { nat_subnet = "edge" }

   resource "aws_nat_gateway" "this" {
     subnet_id = aws_subnet.this[local.nat_subnet].id
     # ...
     lifecycle {
       precondition {
         condition     = local.subnets[local.nat_subnet].public
         error_message = "Il NAT Gateway deve stare in una subnet pubblica."
       }
     }
   }
   ```

2. **Smoke test dopo il deploy** in pipeline: VPC Reachability Analyzer (subnet privata → IGW),
   oppure una probe come quella del lab.
3. **Moduli collaudati** (es. `terraform-aws-modules/vpc`) per le parti standard della rete.

## Trappole incontrate di solito

- Aggiungere una regola inbound al Security Group: inutile, i SG sono stateful.
- Sospettare le NACL: qui sono quelle di default (allow all).
- Dare un IP pubblico all'istanza: "funziona", ma viola il vincolo e non risolve la causa.
