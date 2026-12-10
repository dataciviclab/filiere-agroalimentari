-- Ragione di scambio output/input, media annua dei valori mensili.
-- Stessa formula di mart_ragione_scambio.sql: se la formula cambia là, va
-- aggiornata anche qui. Solo anni completi (12 mesi) e solo mesi con entrambi
-- gli indici.
--
-- Nota: indice_output e indice_input sono medie degli indici, mentre
-- ragione_scambio è la media dei rapporti mensili. Il rapporto delle due medie
-- non coincide esattamente con ragione_scambio: sono due annualizzazioni
-- diverse, entrambe esplicite qui.

WITH base AS (
    SELECT
        anno,
        mese,
        MAX(CASE WHEN categoria_codice = 'TOTAGRICOUT' THEN indice END) AS indice_output,
        MAX(CASE WHEN categoria_codice = 'INPUTAL' THEN indice END) AS indice_input
    FROM clean_input
    WHERE categoria_codice IN ('TOTAGRICOUT', 'INPUTAL')
    GROUP BY anno, mese
),

mensile AS (
    SELECT
        anno,
        mese,
        indice_output,
        indice_input,
        indice_output / NULLIF(indice_input, 0) * 100 AS ragione_scambio
    FROM base
    WHERE indice_output IS NOT NULL AND indice_input IS NOT NULL
),

annuale AS (
    SELECT
        anno,
        AVG(indice_output) AS indice_output,
        AVG(indice_input) AS indice_input,
        AVG(ragione_scambio) AS ragione_scambio,
        COUNT(DISTINCT mese) AS n_mesi
    FROM mensile
    GROUP BY anno
    HAVING COUNT(DISTINCT mese) = 12
)

SELECT
    anno,
    ROUND(indice_output, 2) AS indice_output,
    ROUND(indice_input, 2) AS indice_input,
    ROUND(ragione_scambio, 2) AS ragione_scambio,
    n_mesi,
    ROUND(
        (ragione_scambio / NULLIF(LAG(ragione_scambio) OVER (ORDER BY anno), 0) - 1) * 100,
        2
    ) AS variazione_anno_prec_pct
FROM annuale
ORDER BY anno
