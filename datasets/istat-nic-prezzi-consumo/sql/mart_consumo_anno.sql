-- Indici NIC medi annui per base e categoria.
-- Solo anni completi: la base 2025 (10 mesi nel 2026) non produce righe annuali
-- finché il 2026 non è chiuso. Le basi restano separate in base_anno.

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
