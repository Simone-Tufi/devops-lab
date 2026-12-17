# Metodo di troubleshooting

Il bug non si trova "guardando bene". Si trova **eliminando ipotesi con test che le distinguono**.

## Il ciclo

1. **Osserva**: annota il sintomo esatto. Comando, output, errore copiato parola per parola, ora.
   - Cosa funziona? Cosa non funziona? Da quando? Cosa è cambiato?
2. **Ipotizza**: scrivi **almeno 2** cause possibili. Se ne hai una sola, non hai ancora capito il sistema.
3. **Scegli il test che le distingue**: il comando il cui risultato è diverso a seconda dell'ipotesi vera.
   Un test che dà lo stesso risultato per tutte le ipotesi è tempo perso.
4. **Esegui e registra**: risultato reale, non quello che ti aspettavi.
5. **Aggiorna**: scarta le ipotesi smentite e torna al punto 2 finché ne resta una sola, confermata.
6. **Correggi una cosa alla volta**: se cambi tre cose e funziona, non sai quale delle tre era il problema.
7. **Verifica**: il sintomo originale è sparito? Hai rotto altro?
8. **Postmortem**: distingui
   - **causa immediata**: cosa si è rotto tecnicamente
   - **causa vera**: perché è stato possibile che si rompesse
   - **prevenzione**: quale controllo (test, policy, alert, review) l'avrebbe fermato prima

## Trappole del ragionamento

| Trappola | Come si presenta | Antidoto |
|---|---|---|
| Ancoraggio | Ti fissi sulla prima idea | Scrivi sempre 2+ ipotesi |
| Conferma | Cerchi solo prove a favore | Chiediti: "cosa vedrei se avessi torto?" |
| Stato ≠ funzionamento | "La risorsa è *Available*, quindi funziona" | Verifica il percorso, non lo stato |
| Fidarsi del messaggio d'errore | L'errore descrive dove è esploso, non dove è nato | Risali la catena causale |
| Shotgun debugging | Cambi cose a caso finché va | Una modifica = un'ipotesi |
| "Nessuno ha cambiato niente" | Qualcosa è sempre cambiato | Cerca il cambiamento: git log, CloudTrail, plan |

## Tecniche utili

- **Segui il percorso**: rete → hop per hop; pipeline → step per step; IAM → chi chiede, cosa, su quale risorsa, con quali condizioni.
- **Dividi a metà**: trova un punto intermedio e verifica se lì funziona. Dimezzi lo spazio di ricerca a ogni test.
- **Confronta con uno stato buono**: cosa è diverso tra ciò che funziona e ciò che non funziona?
- **Rendi visibile l'invisibile**: log, flow log, CloudTrail, `terraform plan`, claim del token.
