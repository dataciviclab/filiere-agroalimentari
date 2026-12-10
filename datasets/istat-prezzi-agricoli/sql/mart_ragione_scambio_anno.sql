-- Ragione di scambio output/input, media annua dei valori mensili.
-- Stessa formula di mart_ragione_scambio.sql: se la formula cambia là, va
-- aggiornata anche qui. Solo anni completi (12 mesi).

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
),

annuale AS (
    SELECT
        anno,
        AVG(indice_output) AS indice_output,
        AVG(indice_input) AS indice_input,
        AVG(ragione_scambio) AS ragione_scambio,
        COUNT(*) AS n_mesi
    FROM mensile
    GROUP BY anno
    HAVING COUNT(*) = 12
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
    ) AS ragione_scambio_var_anno_pct
FROM annuale
ORDER BY anno
