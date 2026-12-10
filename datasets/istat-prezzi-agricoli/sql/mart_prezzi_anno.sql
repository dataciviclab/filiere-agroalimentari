-- Indici medi annui dei prezzi agricoli, per tipo e categoria (base 2020 = 100).
-- Solo anni completi: un anno con meno di 12 mesi resta fuori dal mart, così
-- la serie annuale non mescola anni interi e anni in corso.

WITH mensile AS (
    SELECT
        anno,
        mese,
        tipo,
        categoria_codice,
        categoria,
        indice
    FROM clean_input
    WHERE indice IS NOT NULL
),

annuale AS (
    SELECT
        anno,
        tipo,
        categoria_codice,
        categoria,
        ROUND(AVG(indice), 2) AS indice_medio,
        COUNT(DISTINCT mese) AS n_mesi
    FROM mensile
    GROUP BY anno, tipo, categoria_codice, categoria
    HAVING COUNT(DISTINCT mese) = 12
)

SELECT
    anno,
    tipo,
    categoria_codice,
    categoria,
    indice_medio,
    n_mesi,
    ROUND(
        (indice_medio / NULLIF(LAG(indice_medio) OVER (
            PARTITION BY tipo, categoria_codice ORDER BY anno
        ), 0) - 1) * 100,
        2
    ) AS variazione_anno_prec_pct
FROM annuale
ORDER BY tipo, categoria_codice, anno
