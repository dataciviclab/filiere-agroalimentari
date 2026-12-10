-- Indici HICP medi annui per categoria.
-- Solo anni completi (12 mesi): la serie annuale non mescola anni interi e
-- anni in corso.

WITH annuale AS (
    SELECT
        base_anno,
        codice,
        categoria,
        anno,
        ROUND(AVG(indice), 2) AS indice_medio,
        COUNT(DISTINCT mese) AS n_mesi
    FROM clean_input
    WHERE indice IS NOT NULL
    GROUP BY base_anno, codice, categoria, anno
    HAVING COUNT(DISTINCT mese) = 12
)

SELECT
    base_anno,
    codice,
    categoria,
    anno,
    indice_medio,
    n_mesi,
    ROUND(
        (indice_medio / NULLIF(LAG(indice_medio) OVER (
            PARTITION BY base_anno, codice ORDER BY anno
        ), 0) - 1) * 100,
        2
    ) AS variazione_anno_prec_pct
FROM annuale
ORDER BY base_anno, codice, anno
