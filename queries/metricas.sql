-- =====================================================================
-- Caso Customer Management — Marketing (Own Channels) — Q1
-- Métricas y control de presupuesto en SQL
--
-- Supuestos:
--   * Las tablas reflejan las versiones LIMPIAS (ver Secciones 2 y 2b del
--     notebook): id_campana en MAYÚSCULAS, canal/mes normalizados, sin
--     filas duplicadas (EML-003, PSH-003), EML-002 corregido (4500),
--     SMS-005 ingresos = 0, EML-013 agregada como 'No ejecutada'.
--   * tasa_conversion usa ENTREGADOS como denominador (decisión del caso).
--   * "ROI" = ingresos_generados / presupuesto_ejecutado (como define el caso).
--   * Dialecto: ANSI/SQLite-PostgreSQL. Ajustar NULLIF/CAST según motor.
-- Tablas: campanas_resultados, campanas_presupuesto, presupuesto_canal_mes
-- =====================================================================


-- ---------------------------------------------------------------------
-- PARTE 1 — DIAGNÓSTICO DE PERFORMANCE
-- ---------------------------------------------------------------------

-- 1.1 Métricas clave por canal: entrega, apertura (solo Email), CTR,
--     tasa de conversión y ROI (ingresos / ejecutado).
SELECT
    r.canal,
    COUNT(DISTINCT r.id_campana)                                       AS n_campanas,
    SUM(r.entregados)                                                  AS entregados,
    1.0 * SUM(r.entregados)      / NULLIF(SUM(r.audiencia_objetivo), 0) AS tasa_entrega,
    1.0 * SUM(r.aperturas)       / NULLIF(SUM(r.entregados), 0)         AS tasa_apertura,  -- relevante solo Email
    -- CTR excluye campañas marcadas (clics > entregados, ej. EML-012)
    1.0 * SUM(CASE WHEN r.clics <= r.entregados THEN r.clics END)
        / NULLIF(SUM(CASE WHEN r.clics <= r.entregados THEN r.entregados END), 0) AS ctr,
    1.0 * SUM(r.conversiones)    / NULLIF(SUM(r.entregados), 0)         AS tasa_conversion,
    SUM(r.ingresos_generados)                                          AS ingresos,
    SUM(b.presupuesto_ejecutado)                                       AS ppto_ejecutado,
    SUM(b.presupuesto_ejecutado) / NULLIF(SUM(r.conversiones), 0)      AS cpa,
    SUM(r.ingresos_generados)    / NULLIF(SUM(b.presupuesto_ejecutado), 0) AS roi
FROM campanas_resultados r
LEFT JOIN campanas_presupuesto b ON r.id_campana = b.id_campana
GROUP BY r.canal
ORDER BY roi DESC;


-- 1.2 Top 3 campañas con MAYOR tasa de conversión (solo ejecutadas con entregados > 0)
SELECT id_campana, canal, etapa_lifecycle, segmento, mes,
       entregados, conversiones,
       1.0 * conversiones / NULLIF(entregados, 0) AS tasa_conversion,
       ingresos_generados
FROM campanas_resultados
WHERE entregados > 0
ORDER BY tasa_conversion DESC
LIMIT 3;

-- 1.3 Peores 3 campañas por tasa de conversión
SELECT id_campana, canal, etapa_lifecycle, segmento, mes,
       entregados, conversiones,
       1.0 * conversiones / NULLIF(entregados, 0) AS tasa_conversion,
       ingresos_generados
FROM campanas_resultados
WHERE entregados > 0
ORDER BY tasa_conversion ASC
LIMIT 3;


-- 1.4 Mejor combinación CANAL × ETAPA de lifecycle (por ROI y conversión)
SELECT r.canal, r.etapa_lifecycle,
       1.0 * SUM(r.conversiones) / NULLIF(SUM(r.entregados), 0)            AS tasa_conversion,
       SUM(r.ingresos_generados) / NULLIF(SUM(b.presupuesto_ejecutado), 0) AS roi
FROM campanas_resultados r
LEFT JOIN campanas_presupuesto b ON r.id_campana = b.id_campana
WHERE r.etapa_lifecycle IS NOT NULL
GROUP BY r.canal, r.etapa_lifecycle
ORDER BY roi DESC;

-- 1.5 Mejor combinación CANAL × SEGMENTO (por tasa de conversión)
SELECT r.canal, r.segmento,
       1.0 * SUM(r.conversiones) / NULLIF(SUM(r.entregados), 0)            AS tasa_conversion,
       SUM(r.ingresos_generados) / NULLIF(SUM(b.presupuesto_ejecutado), 0) AS roi
FROM campanas_resultados r
LEFT JOIN campanas_presupuesto b ON r.id_campana = b.id_campana
WHERE r.segmento IS NOT NULL
GROUP BY r.canal, r.segmento
ORDER BY tasa_conversion DESC;


-- 1.6 Tendencia mensual por canal (ingresos, conversión y ROI por mes)
SELECT r.canal, r.mes,
       SUM(r.entregados)            AS entregados,
       SUM(r.conversiones)          AS conversiones,
       SUM(r.ingresos_generados)    AS ingresos,
       SUM(b.presupuesto_ejecutado) AS ppto_ejecutado,
       SUM(r.ingresos_generados) / NULLIF(SUM(b.presupuesto_ejecutado), 0) AS roi
FROM campanas_resultados r
LEFT JOIN campanas_presupuesto b ON r.id_campana = b.id_campana
GROUP BY r.canal, r.mes
ORDER BY r.canal,
         CASE r.mes WHEN 'Enero' THEN 1 WHEN 'Febrero' THEN 2 WHEN 'Marzo' THEN 3 END;


-- ---------------------------------------------------------------------
-- PARTE 2 — CONTROL DE PRESUPUESTO
-- ---------------------------------------------------------------------

-- 2.1 Asignado vs ejecutado y % de ejecución por canal
SELECT canal,
       SUM(presupuesto_asignado)   AS asignado,
       SUM(presupuesto_ejecutado)  AS ejecutado,
       100.0 * SUM(presupuesto_ejecutado) / NULLIF(SUM(presupuesto_asignado), 0) AS pct_ejecucion,
       SUM(presupuesto_ejecutado) - SUM(presupuesto_asignado)                    AS desviacion_usd
FROM campanas_presupuesto
GROUP BY canal
ORDER BY pct_ejecucion DESC;

-- 2.2 % de ejecución por canal y mes
SELECT canal, mes,
       SUM(presupuesto_asignado)   AS asignado,
       SUM(presupuesto_ejecutado)  AS ejecutado,
       100.0 * SUM(presupuesto_ejecutado) / NULLIF(SUM(presupuesto_asignado), 0) AS pct_ejecucion
FROM campanas_presupuesto
GROUP BY canal, mes
ORDER BY canal,
         CASE mes WHEN 'Enero' THEN 1 WHEN 'Febrero' THEN 2 WHEN 'Marzo' THEN 3 END;

-- 2.3 Campañas con desviación presupuestaria > 20% (sobre o sub ejecución), en USD
SELECT id_campana, canal, mes,
       presupuesto_asignado,
       presupuesto_ejecutado,
       presupuesto_ejecutado - presupuesto_asignado AS desviacion_usd,
       100.0 * (presupuesto_ejecutado - presupuesto_asignado)
             / NULLIF(presupuesto_asignado, 0)      AS desviacion_pct
FROM campanas_presupuesto
WHERE presupuesto_asignado > 0
  AND ABS(presupuesto_ejecutado - presupuesto_asignado) / presupuesto_asignado > 0.20
ORDER BY desviacion_pct;

-- 2.3b Caso especial: gasto sin presupuesto asignado (asignado = 0)
SELECT id_campana, canal, mes, presupuesto_asignado, presupuesto_ejecutado
FROM campanas_presupuesto
WHERE presupuesto_asignado = 0 AND presupuesto_ejecutado > 0;

-- 2.4 Control por canal: nº de campañas fuera de rango (>20%) y desviación media absoluta
SELECT canal,
       COUNT(*) AS n_campanas,
       SUM(CASE WHEN presupuesto_asignado > 0
                 AND ABS(presupuesto_ejecutado - presupuesto_asignado) / presupuesto_asignado > 0.20
                THEN 1 ELSE 0 END) AS n_campanas_desv_mayor_20,
       AVG(CASE WHEN presupuesto_asignado > 0
                THEN ABS(presupuesto_ejecutado - presupuesto_asignado) / presupuesto_asignado END) * 100
                AS desviacion_abs_media_pct
FROM campanas_presupuesto
GROUP BY canal
ORDER BY desviacion_abs_media_pct;

-- 2.5 Validación cruzada: presupuesto por campaña (Tabla 2) vs planeación oficial (Tabla 3)
SELECT t3.canal, t3.mes,
       t3.presupuesto_total_asignado          AS asignado_oficial,
       SUM(t2.presupuesto_asignado)           AS asignado_campanas,
       SUM(t2.presupuesto_asignado) - t3.presupuesto_total_asignado AS diferencia
FROM presupuesto_canal_mes t3
LEFT JOIN campanas_presupuesto t2
       ON t2.canal = t3.canal AND t2.mes = t3.mes
GROUP BY t3.canal, t3.mes, t3.presupuesto_total_asignado
ORDER BY ABS(SUM(t2.presupuesto_asignado) - t3.presupuesto_total_asignado) DESC;
