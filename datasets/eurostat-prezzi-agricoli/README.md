# Eurostat — prezzi agricoli alla produzione

## Domanda

Quanto vale un prodotto agricolo alla produzione, e come cambia nel tempo?
È la base per confrontare costo, prezzo all'origine e prezzo al consumo.

## Fonte

Eurostat, due dataset SDMX:

- `apri_ap_crpouta` — prezzi assoluti annuali dei prodotti vegetali
- `apri_ap_anouta` — prezzi assoluti annuali dei prodotti animali

Italia, euro, 2000-2024.

## Perimetro

Il clean contiene tutti i prodotti che Eurostat restituisce per l'Italia:
23 serie, 16 vegetali e 7 animali. Il mart `mart_prezzi_prodotti` ne pubblica
tutte e 23 su 8 filiere: cereali, legumi, ortofrutta, frutta secca, olio,
latte, uova e carne. Vino, olive, pere, pesche, pomodori in serra e latte
3,7% non hanno dati italiani in EUR e restano fuori.

Unità originali: EUR per 100 kg / 100 litri / 100 pezzi. Il mart normalizza a
€/kg, €/litro, €/pezzo; per la carne l'unità è `€/kg peso vivo`.

## Output

- `mart_prezzi_prodotti` — serie annuale per prodotto, filiera, unità normalizzata.
- `mart_copertura` — copertura per prodotto: primo/ultimo anno, anni mancanti.

## Note

Vedi `notes.md`.
