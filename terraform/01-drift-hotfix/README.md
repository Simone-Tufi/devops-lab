# Scenario tf-01 — "Nessuno ha toccato il codice"

**Livello:** L2-L3 · **Costo:** ~0 $ (VPC, Security Group, bucket S3 vuoto)

## Il ticket

> **CHG-0391** · Priorità: media
>
> Il job notturno di drift detection ha prodotto un `terraform plan` con modifiche sullo stack `lab-tf-01`.
> Nessuno ha fatto merge su questo codice da una settimana.
>
> - L'on-call di stanotte ha gestito un incidente ed è irraggiungibile fino a lunedì.
> - Il team applicativo scrive: *"Qualsiasi cosa facciate, non rompeteci quello che è stato sistemato stanotte."*
> - Il team sicurezza ricorda la policy **SEC-07**: *tutti i bucket S3 devono avere il versioning attivo.*
>
> Il collega che ha aperto il ticket propone: "Facciamo `terraform apply` e torniamo allo stato del codice."

## Setup

```bash
terraform init
terraform apply                  # crea l'infrastruttura "sana"
./_scripts/incident.sh           # simula la notte dell'incidente
```

`_scripts/incident.sh` simula il collega on-call: **non leggerlo**, è come sbirciare la soluzione.

## Obiettivo

1. **Prima di modificare qualunque cosa**: elenca ogni differenza tra codice e realtà.
2. Per ognuna ricostruisci **cosa** è cambiato, **chi**, **quando** e **perché**, con prove (non supposizioni).
3. Decidi per ognuna: **va riportata nel codice** oppure **va annullata**? Scrivi il criterio nel JOURNAL.
4. Porta codice e realtà ad allinearsi senza rompere l'hotfix e rispettando SEC-07.
5. `./check.sh` deve passare.

## Domanda per il postmortem

La proposta "facciamo `terraform apply`" era giusta? Cosa sarebbe successo?

## Pulizia

```bash
terraform destroy
```
