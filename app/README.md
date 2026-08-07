# Dashboard de rutas comerciales — Henkel / canal ferretero

Frontend React + TypeScript + Tailwind CSS v4. El mapa es MapLibre GL JS + tiles de
OpenFreeMap (gratis, sin API key). Todo el dashboard salvo `AlertsView` lee datos reales
en vivo — ver "Estado actual" abajo.

## Desarrollo local

Necesitás DOS procesos corriendo: el backend (`app/api/`) y este frontend.

```bash
# Terminal 1 — backend, ver app/api/README.md para el detalle
cd app/api
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # completar SUPABASE_SERVICE_ROLE_KEY, ver app/api/README.md
uvicorn index:app --reload --port 8000

# Terminal 2 — este frontend
cd app
npm install
cp .env.local.example .env.local   # si no existe, ver mas abajo
npm run dev
```

`app/.env.local` (gitignored, no se comitea) tiene que traer:
```
VITE_API_BASE=http://localhost:8000
```
Sin esto, el frontend intenta hablarle al backend por el mismo origen (`""`), que
funciona en producción (Vercel) pero no en desarrollo local donde Vite y uvicorn corren
en puertos separados.

## Estado actual (2026-08-06)

Todo lee datos reales de Supabase salvo `AlertsView` (`src/data/datosEjemplo.ts`, la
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

Nada de esto lee Supabase directo desde el navegador: RLS está cerrado a
`anon`/`authenticated` a propósito (sin capa de auth todavía), así que todo pasa por el
backend en `app/api/` — ver ese README para cómo está armado y cómo se despliega.

## Estructura

- `src/components/` — un componente por vista/pieza (`MapView`, `CoverageView`,
  `SalesView`, `DetalleRutaPanel`, `AlertsView`, `Header`).
- `src/api.ts` — único lugar que sabe la URL del backend y los tipos de las respuestas.
- `src/data/datosEjemplo.ts` — lo que queda de ejemplo (alertas) + `MESES_DISPONIBLES`.
- `Design UI Mockup/` en la raíz del repo es el mockup de Figma Make original — se usó
  como referencia para el diseño, no es parte de esta app.
