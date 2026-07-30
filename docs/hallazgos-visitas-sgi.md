# Hallazgos — export real de visitas SGI

**Fecha:** 2026-07-30
**Estado:** 🟡 En pausa — falta el archivo con coordenadas reales antes de importar y de construir el mapa.

## Qué se recibió

El archivo de muestra original (`sgi (con coordenadas)/VISITAS_..._archivo de muestra.xls`, ver el modelo de datos) fue reemplazado por 4 CSV reales, exportados directamente de SGI:

| Archivo | Filas |
|---|---:|
| VISITAS_29-07-2026_18-03-41.csv | 48.932 |
| VISITAS_29-07-2026_18-25-54.csv | 32.721 |
| VISITAS_29-07-2026_18-39-36.csv | 8.718 |
| VISITAS_29-07-2026_18-47-24.csv | 36.671 |
| **Total** | **127.042** |

Los 4 comparten el mismo esquema (35 columnas, delimitador `;`, codificación Latin-1/Windows-1252 — no UTF-8, cuidado con tildes al parsear). Rango de fechas real: **2025-01-07 a 2026-07-28** (~1.5 años de historial).

## Cobertura real en CENTRO (alcance actual del proyecto)

| Métrica | Valor |
|---|---:|
| Visitas en CENTRO | 59.484 |
| Puntos de venta distintos (`ID PV`) | **2.985** |
| Asesores distintos | 22 |
| Códigos de ruta distintos (`CODIGO CLIENTE ASESOR`) | 5 |

Los 5 códigos de ruta son exactamente **ESF-D-007, 008, 009, 010, 011** — los mismos que ya conocíamos de `Ruteros/CENTRO/`. Se validó el cruce: **93% de los `ID PUNTO VENTA` de los Ruteros ya tienen historial real de visitas** en este export (`ID PV` = `ID PUNTO VENTA`, confirmado como la misma llave).

Que haya 22 asesores distintos pero solo 5 rutas activas hoy es consistente con el diseño de `asignaciones_ruta` (rotación de vendedores sobre una ruta estable a lo largo de 1.5 años).

## Campos nuevos que no teníamos

- `FECHA INICIAL` / `FECHA FINAL`: timestamp real de inicio y fin de cada visita (duración real).
- `EFECTIVIDAD`: `EFECTIVA` / `NO EFECTIVA` — limpio, dos valores.
- `ESTADO`: vocabulario mucho más rico que el `visitas.resultado` que dejamos en el esquema (`OK`, `PDV CERRADO`, `PDV NO EXISTE`, `DIRECCION ERRADA`, `ENCARGADO PDV NO DISPONIBLE`, `CAMBIO DE RUTA...`, `INCAPACIDAD ESF`, etc.). **Pendiente:** remapear este catálogo real contra el CHECK constraint de `visitas.resultado` antes de importar — probablemente necesite ampliarse o agregar una tabla de motivos de no-visita, similar a `causales_no_entrega` en ventas.
- `SUBCANAL`: más granular que antes (`FERRETERIA`, `DEPOSITO DE MATERIALES`, `PAPELERO`, `VIDRIERIA`, `ABARROTERO`, `ELECTRICO`, `PINTURAS`, `CERÁMICOS`, `SUPERETE`, `CACHARRERO`).

## El vacío que sigue abierto: coordenadas

A pesar del nombre de la carpeta ("sgi con coordenadas"), **ninguna de las 35 columnas trae latitud/longitud**. Se revisó específicamente `CÓDIGO LOCALIZADOR` (el único campo que podría ser un código de geolocalización) y está vacío en las 127.042 filas, sin excepción.

**Decisión (2026-07-30):** no se simula ni se geocodifica por ahora. El usuario va a conseguir un documento aparte con las coordenadas reales. Se documenta este hallazgo y se pausa tanto la importación a Supabase como la construcción del mapa hasta que ese archivo llegue.

## Próximos pasos (cuando llegue el archivo de coordenadas)

1. Cruzar el archivo de coordenadas contra `ID PV` / `ID PUNTO VENTA` (llave ya validada al 93%).
2. Construir el pipeline de importación real hacia las tablas ya creadas en Supabase (`clientes`, `rutas`, `vendedores`, `asignaciones_ruta`, `rutas_puntos`, `visitas`) — remapeando primero el catálogo de `ESTADO` mencionado arriba.
3. Implementar el componente de mapa (MapLibre GL JS) sobre datos reales: carga de puntos, marcadores, zoom, capas, clustering y rutas — ver el documento de arquitectura y el de UI/UX ya publicados para el diseño acordado.
