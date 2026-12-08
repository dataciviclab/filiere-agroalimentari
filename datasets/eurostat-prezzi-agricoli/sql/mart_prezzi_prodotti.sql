-- Eurostat PREZZI: prodotti agricoli con dati italiani in EUR, per filiera.
-- La fonte (apri_ap_crpouta + apri_ap_anouta, geo=IT, currency=EUR) pubblica
-- 23 serie: 16 prodotti vegetali e 7 animali. Vino, olive, pere, pesche,
-- pomodori in serra e latte 3,7% non hanno dati italiani e restano fuori dal
-- mart; il clean resta completo.
-- Unità: la carne è quotata per 100 kg di peso vivo, le altre colture per
-- 100 kg, l'olio per 100 litri, le uova per 100 pezzi.

WITH mappa AS (
    SELECT * FROM (
        VALUES
            ('01110000', 'Grano tenero', 'cereali'),
            ('01120000', 'Grano duro', 'cereali'),
            ('01400000', 'Avena', 'cereali'),
            ('01500000', 'Mais', 'cereali'),
            ('01600000', 'Riso', 'cereali'),
            ('02220000', 'Fagioli secchi', 'legumi'),
            ('04121000', 'Pomodori (pieno campo)', 'ortofrutta'),
            ('05120000', 'Patate (coltura principale)', 'ortofrutta'),
            ('06110000', 'Mele', 'ortofrutta'),
            ('06210000', 'Arance', 'ortofrutta'),
            ('06220000', 'Mandarini', 'ortofrutta'),
            ('06230000', 'Limoni', 'ortofrutta'),
            ('06194110', 'Noci', 'frutta_secca'),
            ('06194120', 'Nocciole', 'frutta_secca'),
            ('06194130', 'Mandorle', 'frutta_secca'),
            ('08100000', 'Olio extravergine di oliva', 'olio'),
            ('11110000', 'Bovini giovani', 'carne'),
            ('11120000', 'Vitelli', 'carne'),
            ('11210000', 'Suini leggeri', 'carne'),
            ('11411000', 'Agnelli da latte', 'carne'),
            ('11510000', 'Polli (vivo)', 'carne'),
            ('12112000', 'Latte bovino (grassi effettivi)', 'latte'),
            ('12200000', 'Uova fresche', 'uova')
    ) AS t(prodotto_codice, prodotto, filiera)
)

SELECT
    c.anno,
    m.filiera,
    c.prodotto_codice,
    m.prodotto,
    c.unita,
    CASE
        WHEN c.unita LIKE '%live weight%' THEN '€/kg peso vivo'
        WHEN c.unita LIKE '%kg%' THEN '€/kg'
        WHEN c.unita LIKE '%litre%' THEN '€/litro'
        WHEN c.unita LIKE '%item%' THEN '€/pezzo'
        ELSE NULL
    END AS unita_base,
    ROUND(c.valore / 100.0, 4) AS valore_eur_per_unita,
    c.valore AS valore_originale,
    c.flag
FROM clean_input c
JOIN mappa m ON c.prodotto_codice = m.prodotto_codice
ORDER BY m.filiera, m.prodotto, c.anno
