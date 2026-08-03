# Dashboard de rutas comerciales — Henkel / canal ferretero

Frontend del dashboard, React + TypeScript + Tailwind CSS v4. Reimplementa el mockup de `Design UI Mockup/` como
una app real y propia (sin las herramientas específicas de Figma Make), traducida al español y con los datos de
ejemplo marcados explícitamente como tales.

## Desarrollo

```
npm install
python3 scripts/exportar_mapa.py   # genera public/data/*.geojson (real, gitignored)
npm run dev
```

El mapa no va a mostrar puntos si no corres el script de exportación primero — lee de Supabase (vía `supabase db
query --linked`, misma sesión de CLI ya autenticada) y no necesita credenciales propias.

## Estado actual

- Header, panel de cobertura, ventas por ruta y alertas están construidos con la paleta oficial de Henkel.
- Los KPIs de cobertura/cumplimiento y las alertas siguen siendo de ejemplo (`src/data/datosEjemplo.ts`) — el aviso
  en el header lo deja explícito. Los conteos estructurales (5 rutas, 1.676 puntos de venta, 2 PDV sin geocodificar,
  cuota no disponible, PDV por ESF) sí son reales, verificados contra Supabase.
- **El mapa (`src/components/MapView.tsx`) ya es real**: MapLibre GL JS + tiles de OpenFreeMap (gratis, sin API key),
  cargando los 1.676 puntos de venta reales con coordenada desde `public/data/puntos_venta.geojson`. Tiene
  clustering nativo, zoom, capas (puntos / ruta trazada) y dibuja la secuencia real de un día de cada ESF desde
  `public/data/rutas_dia.json`. Ambos archivos se regeneran con `scripts/exportar_mapa.py` — nunca se comitean
  porque traen nombre, dirección y coordenada real de cada cliente (ver `.gitignore`).
- Pendiente: la app todavía no lee Supabase en vivo desde el navegador (RLS sigue cerrado a anon/authenticated,
  a propósito) — los datos del mapa son un export estático hasta que se resuelva esa capa de acceso.
