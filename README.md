# caso-marketing-meli

## 📌 Descripción del caso

Análisis de las campañas de **canales propios (Email / Push / SMS)** ejecutadas durante el **Q1** para **Mercado Libre**.

El objetivo es evaluar el desempeño de cada canal, identificar oportunidades de optimización y generar recomendaciones accionables a partir de las métricas de envío, entrega, apertura, clics y conversión.

## 📁 Estructura del repositorio

```
caso-marketing-meli/
├── README.md              # Este archivo
├── .gitignore             # Archivos y carpetas ignorados por Git
├── data/
│   ├── raw/               # Datos crudos sin procesar (.gitkeep)
│   └── clean/             # Datos limpios y procesados (.gitkeep)
├── notebooks/
│   └── analisis.ipynb     # Notebook principal de análisis
├── queries/
│   └── metricas.sql       # Consultas SQL (Parte 1 y Parte 2)
└── entregable/
    └── uso_ia_generativa.md  # Documentación del uso de IA generativa
```

> Nota: los archivos `.xlsx` dentro de `data/raw/` y `data/clean/` están excluidos del control de versiones (ver `.gitignore`).

## ✅ Mapa de entregables del caso

| Requerimiento del caso | Dónde está |
|---|---|
| Paso previo — limpieza y validación de datos | `notebooks/analisis.ipynb` — Secciones 2 y 2b |
| Parte 1 — diagnóstico de performance | Notebook Sección 3 + `queries/metricas.sql` (1.x) |
| Parte 2 — control de presupuesto | Notebook Sección 5 + `queries/metricas.sql` (2.x) |
| Parte 3 — insights y plan de acción Q2 | Notebook Sección 6 |
| Visualizaciones | Notebook Sección 4 |
| Queries / scripts | `queries/metricas.sql` y el propio notebook |
| Documentación del uso de IA generativa | `entregable/uso_ia_generativa.md` |

## ▶️ Cómo correr el notebook

1. **Clonar el repositorio**

   ```bash
   git clone https://github.com/<usuario>/caso-marketing-meli.git
   cd caso-marketing-meli
   ```

2. **Crear y activar un entorno virtual** (recomendado)

   ```bash
   python -m venv .venv
   source .venv/bin/activate      # En Windows: .venv\Scripts\activate
   ```

3. **Instalar dependencias**

   ```bash
   pip install jupyter pandas numpy matplotlib openpyxl
   ```

4. **Colocar los datos**

   Ubicar los archivos de datos crudos en `data/raw/`.

5. **Iniciar Jupyter y abrir el notebook**

   ```bash
   jupyter notebook notebooks/analisis.ipynb
   ```

   Ejecutar las celdas en orden de arriba hacia abajo.
