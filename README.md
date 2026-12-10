# Henkel — Dashboard de rutas comerciales (canal ferretero)

Dashboard de cobertura, ventas y rutero día a día para la fuerza comercial de Henkel en
el canal ferretero, en las regionales Centro, Antioquia, Costa, Pacífico y Oriente (brands
Loctite/Pattex/Sista/Tangit). Ejecutado por Eficacia.

**Para retomar el trabajo** (estado de la base, pendientes y reglas acordadas), leer
`docs/estado-y-continuidad.md`.

**Para mostrar la página en una presentación**, el caso de ejemplo (ruta, día, cifras y
cómo se eligió) está en `docs/caso-ejemplo-presentacion.md`.

## Modo de operación actual: local, sin servicios en la nube

Desde 2026-12-10 la aplicación corre completa en un equipo local. Ya no depende de
Supabase ni de Vercel: la API lee la base unificada que se exportó a Excel
(`datos/Henkel_ferretero_base_unificada_2026-12-03.xlsx`, hojas Rutas, Tiendas, Rutero y
Ventas) y arma con ella una base DuckDB en `datos/.cache/` (se genera sola la primera vez,
tarda unos 20 segundos, y se rehace si el Excel cambia). Las vistas que antes vivían en
Supabase se reproducen en `app/api/base_local.py` con la misma lógica (venta = fuentes
`SELL_OUT` y `PEDIDO`).

El Excel contiene datos personales de clientes (NIT, nombres, direcciones). Su uso está
sujeto a la Ley 1581 de 2012 y es solo para el equipo que recibe el proyecto.

## Estructura del repo

- `app/` — frontend (React + TypeScript + Vite) y API (`app/api/`, FastAPI). Ver
  `app/README.md` y `app/api/README.md`.
- `datos/` — base unificada en Excel que alimenta la API.
- `supabase/` — histórico: esquema, migraciones y ETL de cuando la base vivía en
  Supabase. Sirve como referencia de cómo se construyeron las vistas; la aplicación ya no
  lo usa.
- `docs/` — hallazgos de datos reales y diseños.

## Correr la aplicación

Requisitos: Python 3.11 o superior y Node.js 20 o superior.

1. API (terminal 1):

   ```bash
   cd app/api
   python3 -m venv venv
   source venv/bin/activate          # en Windows: venv\Scripts\activate
   pip install -r requirements.txt
   uvicorn index:app --port 8000
   ```

2. Frontend (terminal 2):

   ```bash
   cd app
   npm install
   npm run dev
   ```

3. Abrir http://localhost:5173. Vite reenvía `/api/*` a `http://localhost:8000`.

Para usar otro Excel con la misma estructura, dejarlo en `datos/` con un nombre que
contenga `base_unificada` (se toma el más reciente) o indicar la ruta con la variable de
entorno `BASE_EXCEL`.

## Actualizar los datos

La API solo lee el Excel. Para incorporar meses nuevos se agregan las filas en las hojas
Rutero y Ventas (y las tiendas nuevas en Tiendas), con las mismas columnas, y se reinicia
la API: la base local se rehace sola.
