# Diseño — caché de distancia y tiempo entre paradas de ruta

**Fecha:** 2026-08-01
**Estado:** 🔵 Diseño acordado, sin implementar todavía.
**Documento completo:** https://claude.ai/code/artifact/8c7ac2d5-fc02-49f9-8bf6-364057c42790

## Decisión

Para mostrar km/tiempo entre cada parada consecutiva de una ruta (panel derecho del dashboard), se calcula y se **cachea por par de puntos** (`cliente_origen_id` → `cliente_destino_id`), no por ruta completa. La distancia/tiempo real entre A y B no depende de qué ruta ni qué día los usa — solo de las dos coordenadas y el perfil de viaje. Dado que las mismas zonas/vecinos se revisitan en ciclo mes tras mes, cachear por par hace que cada combinación única cueste una consulta externa una sola vez en la vida del sistema, en vez de una vez por ruta-día.

Efecto colateral: al consultar de a 2 paradas (sin waypoints intermedios), toda llamada califica para el tier gratuito de Google ("Essentials", ≤10 waypoints) — evita el problema de tier que sí aplicaría si se pidiera la ruta completa de una vez (20-45 paradas cae en el tier "Pro", de pago).

## Proveedor

- **Primario:** OpenRouteService (gratis, 2.500 solicitudes/día, basado en OSM — misma filosofía que los tiles de OpenFreeMap ya elegidos para el mapa).
- **Alternativa documentada, no activa:** Google Routes API, por si se detectan huecos de cobertura vial de OSM en ciudades intermedias de otras regionales.
- El proveedor queda como dato guardado por fila, no como decisión fija del sistema.

## Modelo de datos (nueva tabla, pendiente de migración)

`tramos_distancia`: `tramo_id` PK, `cliente_origen_id`/`cliente_destino_id` (FK → `clientes`), `perfil_viaje`, `proveedor`, `distancia_metros`, `duracion_segundos`, `geometria` (opcional, `geometry(LineString,4326)`), `fecha_calculo`. Único por `(cliente_origen_id, cliente_destino_id, perfil_viaje)` — origen y destino se guardan por separado (no se asume simetría, por calles de un solo sentido).

**Invalidación:** un disparador sobre `clientes` borra los tramos que involucren a un cliente cuando su `coordenadas` cambia de valor. No se recalcula de inmediato — se recalcula perezosamente la próxima vez que alguien pida ver esa ruta.

## Flujo

Al pedir el detalle de una ruta: se buscan los tramos consecutivos en `tramos_distancia`; si falta alguno, se hace **una sola llamada** a la API de ruteo con todos los puntos de la ruta en orden (eficiente en cupo), se separa la respuesta en tramos individuales y cada uno se guarda por separado para reutilizarlo en cualquier ruta futura que comparta ese par.

## Volumen estimado

~11-13 rutas activas a nivel nacional (proyectado desde las 5 de CENTRO), ~2.800-3.500 llamadas para reconstruir un año completo una sola vez, ~250-300/mes en operación — $0 con OpenRouteService a este volumen, y bajando con el tiempo a medida que el caché madura.

## Abierto

- **Perfil de viaje** (a pie / moto / carro): sin confirmar. Se asume `DRIVING` de partida — es solo un parámetro, no afecta el diseño de la tabla.
- **Geometría de la línea real sobre calle**: columna opcional, se llena con la misma llamada si más adelante se decide reemplazar la línea recta del MVP del mapa.
- **Si la API de ruteo no responde**: el panel debe mostrar "distancia no disponible" para ese tramo sin bloquear el resto — es un dato que enriquece, el mapa no depende de esto.
