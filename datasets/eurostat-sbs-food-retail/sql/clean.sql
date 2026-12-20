-- Eurostat SBS — perimetro retail alimentare.
-- Fonti: sbs_na_dt_r2 (2008-2020) + sbs_ovw_act (2021-2024), via source sdmx.
-- NACE: 4711 + 4721 + 4722 + 4723 + 4724 + 4725 + 4729 + 4781.
-- Esclusi: tabacco 4726, commercio non-food 4719, online 479.

WITH src AS (
    SELECT
        cast_int(year) AS anno,
        replace(normalize_string(nace_r2), 'G', '') AS nace_codice,
        normalize_string(COALESCE(indic_sb, indic_sbs)) AS indicatore,
        CASE
            WHEN indic_sb IS NOT NULL THEN 'sbs_na_dt_r2'
            ELSE 'sbs_ovw_act'
        END AS fonte_dataset,
        CASE
            WHEN indic_sb IS NOT NULL THEN 'personnel_costs'
            ELSE 'employee_benefits_expense'
        END AS definizione_costo_lavoro,
        cast_double(value) AS valore
    FROM raw_input
    WHERE normalize_string(year) IS NOT NULL
      AND (value IS NOT NULL AND normalize_string(value) <> '')
      AND (
          (indic_sb IS NOT NULL AND cast_int(year) BETWEEN 2008 AND 2020)
          OR (indic_sbs IS NOT NULL AND cast_int(year) BETWEEN 2021 AND 2024)
      )
),

aggregato AS (
    SELECT
        anno,
        nace_codice,
        fonte_dataset,
        definizione_costo_lavoro,
        MAX(CASE
            WHEN (fonte_dataset = 'sbs_na_dt_r2' AND indicatore = 'V12150')
              OR (fonte_dataset = 'sbs_ovw_act' AND indicatore = 'AV_MEUR')
            THEN valore * 1000000.0
        END) AS va_eur,
        MAX(CASE
            WHEN (fonte_dataset = 'sbs_na_dt_r2' AND indicatore = 'V13310')
              OR (fonte_dataset = 'sbs_ovw_act' AND indicatore = 'EXPN_SAL_BEN_MEUR')
            THEN valore * 1000000.0
        END) AS costo_lavoro_eur,
        MAX(CASE
            WHEN fonte_dataset = 'sbs_ovw_act' AND indicatore = 'HW_NR'
            THEN valore
        END) AS ore,
        MAX(CASE
            WHEN (fonte_dataset = 'sbs_na_dt_r2' AND indicatore = 'V11110')
              OR (fonte_dataset = 'sbs_ovw_act' AND indicatore = 'ENT_NR')
            THEN valore
        END) AS imprese
    FROM src
    WHERE nace_codice IN ('4711', '4721', '4722', '4723', '4724', '4725', '4729', '4781')
    GROUP BY 1, 2, 3, 4
)

SELECT
    a.anno,
    a.nace_codice,
    CASE a.nace_codice
        WHEN '4711' THEN 'Supermercati, discount e minimercati'
        WHEN '4721' THEN 'Frutta e verdura'
        WHEN '4722' THEN 'Carne e prodotti a base di carne'
        WHEN '4723' THEN 'Pesce, crostacei e molluschi'
        WHEN '4724' THEN 'Pane, dolci e prodotti da forno'
        WHEN '4725' THEN 'Bevande'
        WHEN '4729' THEN 'Altri alimentari specializzati'
        WHEN '4781' THEN 'Mercati e banchi alimentari'
    END AS nace,
    CASE
        WHEN a.nace_codice = '4711' THEN 'supermercati'
        WHEN a.nace_codice = '4781' THEN 'mercati'
        ELSE 'specializzati'
    END AS segmento,
    a.va_eur,
    a.costo_lavoro_eur,
    a.ore,
    a.imprese,
    ROUND(a.costo_lavoro_eur / NULLIF(a.va_eur, 0) * 100, 2) AS quota_lavoro_pct,
    ROUND(a.va_eur / NULLIF(a.ore, 0), 2) AS va_per_ora_eur,
    'Eurostat SBS' AS fonte,
    a.fonte_dataset,
    a.definizione_costo_lavoro,
    CASE
        WHEN a.fonte_dataset = 'sbs_na_dt_r2'
            THEN 'VA at factor cost; personnel costs; ore non disponibili.'
        ELSE 'Value added; employee benefits expense.'
    END AS nota
FROM aggregato a
WHERE a.anno BETWEEN 2008 AND {year}
  AND a.nace_codice IN ('4711', '4721', '4722', '4723', '4724', '4725', '4729', '4781')
