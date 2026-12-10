# Dashboard de rutas comerciales — Henkel / canal ferretero

Frontend React + TypeScript + Tailwind CSS v4. El mapa es MapLibre GL JS + tiles de
OpenFreeMap (gratis, sin API key). Todo el dashboard salvo `AlertsView` lee datos reales
en vivo — ver "Estado actual" abajo.

## Desarrollo local

Se necesitan dos procesos: la API (`app/api/`) y este frontend.

```bash
# Terminal 1 — API, ver app/api/README.md
cd app/api
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
uvicorn index:app --reload --port 8000

# Terminal 2 — este frontend
cd app
npm install
npm run dev
```

Vite reenvía `/api/*` a `http://localhost:8000` (ver `vite.config.ts`). Si la API corre
en otra dirección, definir `VITE_API_BASE` en `app/.env.local` (ver `.env.local.example`).

## Estado actual (2026-08-06)

Todo lee datos reales (la base unificada de `datos/`, servida por la API) salvo `AlertsView` (`src/data/datosEjemplo.ts`, la
tabla `alertas` existe en el esquema pero nada la llena todavía — no hay ni siquiera un
concepto de "qué dispara una alerta" definido).

- **Mapa de cobertura**: puntos reales, clustering, recorrido real trazado por ruta+día.
- **Ventas por ruta**: total del mes, tendencia, tabla por ruta — de la tabla `ventas`
  real (auditada fila por fila contra el Excel fuente).
- **Detalle día a día de cada ruta**: agenda real (`rutas_puntos`) + venta real
  (`ventas`) cruzadas por fecha. Sin venta por punto individual (ninguna fuente la da de
  forma confiable, ver `app/api/README.md`).
- **Filtro de mes**: compartido entre Cobertura y Ventas (estado en `App.tsx`), acotado a
  feb-jul 2026 — el rango real donde hay rutero cargado.

El navegador no lee los datos directamente: todo pasa por la API de `app/api/`.

## Estructura

- `src/components/` — un componente por vista/pieza (`MapView`, `CoverageView`,
  `SalesView`, `DetalleRutaPanel`, `AlertsView`, `Header`).
- `src/api.ts` — único lugar que sabe la URL del backend y los tipos de las respuestas.
- `src/data/datosEjemplo.ts` — lo que queda de ejemplo (alertas) + `MESES_DISPONIBLES`.
- `Design UI Mockup/` en la raíz del repo es el mockup de Figma Make original — se usó
  como referencia para el diseño, no es parte de esta app.
