# Dashboard de rutas comerciales — Henkel / canal ferretero

Frontend del dashboard, React + TypeScript + Tailwind CSS v4. Reimplementa el mockup de `Design UI Mockup/` como
una app real y propia (sin las herramientas específicas de Figma Make), traducida al español y con los datos de
ejemplo marcados explícitamente como tales.

## Desarrollo

```
npm install
npm run dev
```

## Estado actual

- Header, panel de cobertura, ventas por ruta y alertas están construidos con la paleta oficial de Henkel.
- Los datos que se muestran son de ejemplo (`src/data/datosEjemplo.ts`) — el aviso en el header lo deja explícito.
  Los conteos estructurales (5 rutas, 1.676 puntos de venta, 2 PDV sin geocodificar, cuota no disponible) sí son
  reales, verificados en `../docs/hallazgos-visitas-sgi.md`.
- El área de mapa es un placeholder — la integración con MapLibre GL JS y datos reales de Supabase es la siguiente
  fase (ver `../docs/`).
