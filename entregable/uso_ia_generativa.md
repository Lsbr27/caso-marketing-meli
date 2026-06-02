# Documentación del uso de IA generativa

Como permite el enunciado del caso, usé IA generativa como **asistente** del análisis.
A continuación documento qué herramienta usé, cómo la usé y un ejemplo real de
prompt + output. Todas las decisiones de negocio, los criterios de limpieza y la
interpretación de resultados fueron revisados y validados por mí.

## Herramienta utilizada

- **Claude Code (Anthropic)** — asistente de IA en el entorno de desarrollo (VS Code).
  Lo usé para acelerar la exploración de datos, escribir y depurar código pandas/SQL,
  estructurar el notebook y redactar la documentación.

## Cómo la usé

1. **Exploración y diagnóstico de calidad de datos.** Le pedí que inspeccionara las
   tres tablas y detectara problemas (valores imposibles, categorías inconsistentes,
   nulos, duplicados, claves cruzadas). Cada hallazgo lo verifiqué contra los datos.
2. **Generación de código.** Escribió las celdas del notebook (limpieza, KPIs,
   gráficos) y las queries SQL a partir de mis instrucciones. Yo definí las reglas de
   negocio (p. ej. denominador de la tasa de conversión = entregados).
3. **Validación.** Ejecutó el pipeline completo varias veces para confirmar que todo
   corre sin errores y que los números cuadran (p. ej. validación cruzada contra la
   Tabla 3 de presupuesto).
4. **Decisiones de limpieza.** Le pedí que documentara cada problema con el formato
   *Problema encontrado / Decisión*, y que NO corrigiera valores arbitrariamente sin
   justificación (las decisiones quedaron trazadas en la Sección 2b).

### Aporte concreto de la IA al análisis

Dos hallazgos de calidad **no triviales** surgieron del trabajo asistido por IA y
cambiaron los resultados:

- **`PSH-003` duplicada** en `campanas_presupuesto`: explicaba la descuadre de
  +500 USD en Push/Enero y, vía el `JOIN`, inflaba las métricas de Push.
- **`EML-003` duplicada de forma idéntica** en `campanas_resultados`: doble-contaba
  las métricas de Email.

Ambas se detectaron porque, al construir la tabla unificada, el número de filas no
cuadraba — un control que la IA propuso y que validé manualmente.

## Ejemplo real de prompt + output

**Prompt (mío):**

> "En el notebook analisis.ipynb, agrega una sección 2b llamada '2b. Decisiones de
> Limpieza'. Aplica correcciones sobre los dataframes limpios... Corrección 3 — PSH-008:
> la tasa de conversión se calculará como conversiones/entregados en todo el análisis,
> no conversiones/clics. Esto hace que PSH-008 sea válida... no hardcodear."

**Output (resumen de lo que produjo la IA):**

> Detectó que la Sección 2.1 había anulado (`NaN`) la columna `conversiones` de
> PSH-008 por la regla `conversiones > clics`. Como la Corrección 3 cambia el
> denominador a `entregados`, PSH-008 vuelve a ser válida, así que **restauró el valor
> original desde `df_resultados`** (sin escribir el número a mano) y limpió su flag:
>
> ```python
> id_psh = res_clean['id_campana'] == 'PSH-008'
> val_orig = df_resultados.loc[df_resultados['id_campana'].str.upper() == 'PSH-008',
>                              'conversiones'].iloc[0]
> res_clean.loc[id_psh, 'conversiones'] = val_orig
> res_clean.loc[id_psh, 'flag_dq'] = (res_clean.loc[id_psh, 'flag_dq']
>                                     .str.replace('conversiones>clics', '', regex=False)
>                                     .str.strip(';'))
> ```
>
> Además señaló la dependencia entre la 2.1 y la 2b y la documentó con una nota, para
> que el código fuera reproducible al ejecutarse en orden.

## Criterio de control

- Verifiqué cada número que la IA reportó volviendo a ejecutar el notebook.
- Revisé que las decisiones de limpieza tuvieran justificación de negocio, no solo
  conveniencia técnica.
- Las conclusiones, recomendaciones y el plan de acción Q2 son míos; la IA ayudó a
  redactarlos y a respaldarlos con los cálculos.
