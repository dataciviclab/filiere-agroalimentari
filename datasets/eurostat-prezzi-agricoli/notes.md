# Note — eurostat_prezzi_agricoli

## Scelte

- **Due dataset in un candidate**: colture e animali hanno schema quasi identico;
  il clean li unisce e deriva `gruppo`.
- **Support codelists**: `PROD_VEG`, `PROD_ANI` per le label, `OBS_FLAG` per i flag
  di qualità. Le label Eurostat includono l'unità nel nome: il clean separa
  `prodotto` e `unita`.
- **Normalizzazione**: il mart divide per 100 e converte in €/kg, €/litro, €/pezzo.
  È una comodità di lettura, non un cambio di unità della fonte.
- **Selezione mart**: 23 prodotti, tutte le serie con dati italiani in EUR
  (16 vegetali + 7 animali), su 8 filiere: cereali, legumi, ortofrutta,
  frutta secca, olio, latte, uova, carne. Il clean resta completo.
- **Prodotti assenti dalla fonte**: vino da tavola e di qualità, uva da vino,
  olive da tavola e da olio, pere, pesche, pomodori in serra e latte bovino
  3,7% non hanno dati Eurostat per l'Italia in EUR: non entrano nel mart.
- **Nuove serie Eurostat**: il mart pubblica solo i codici presenti nella mappa.
  Se la fonte aggiunge serie, `mart_copertura` le mostra ma il mart non le
  include finché la mappa non viene aggiornata: la validazione non fallisce
  sulle aggiunte, solo sulle rimozioni (`min_rows`).
- **Unità**: la carne è quotata per 100 kg di **peso vivo**, quindi `unita_base`
  è `€/kg peso vivo`; non è un prezzo di carcassa e non va confrontato con i
  prezzi al dettaglio.

## Limiti

- Prezzi **annuali**, non mensili. Per il 2026 non c'è ancora l'annuale.
- Prezzi alla produzione, IVA esclusa; non sono prezzi al consumo.
- La copertura varia per prodotto: `mart_copertura` lo rende esplicito.
- Eurostat non espone un prezzo per la pasta o per il formaggio: la trasformazione
  resta fuori.
- Il vino non ha un prezzo assoluto Eurostat per l'Italia: esiste solo come
  indice mensile ISTAT (`venduto: Vino`), non come €/unità.

## Prossimo passo

Unire questi livelli agli indici mensili ISTAT e, se si sblocca l'accesso,
ai prezzi al consumo MIMIT/ISMEA.
