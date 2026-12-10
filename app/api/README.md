# API — dashboard de rutas comerciales

API mínima en FastAPI. Lee la base unificada en Excel de `datos/` y la sirve al
frontend; el navegador no accede a los datos de otra forma.

## Cómo obtiene los datos

`base_local.py` busca el Excel (variable `BASE_EXCEL` o el `datos/*base_unificada*.xlsx`
más reciente), carga las hojas Rutas, Tiendas, Rutero y Ventas en una base DuckDB
(`datos/.cache/`, ignorada por git) y materializa ahí las mismas vistas que antes
existían en Supabase (`v_rutas_resumen`, `v_ventas_ruta_mes`, `v_clientes_resumen`,
etc.). La base se rehace sola cuando cambia el Excel.

`BaseLocal` imita la parte del cliente de Supabase que usa `index.py`
(`table().select().eq().order().range().execute()`), así que los endpoints no cambiaron
al pasar a modo local.

## Desarrollo local

```
cd app/api
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn index:app --reload --port 8000
```

No requiere variables de entorno ni credenciales.

## Endpoints

| Ruta | Qué devuelve |
|---|---|
| `GET /api/health` | chequeo simple |
| `GET /api/rutas` | rutas reales (sin las ocultas) con conteo de puntos de venta en rutero, regional y distribuidores con venta |
| `GET /api/resumen?regional=COSTA` | puntos de venta EN RUTERO y cuántos siguen sin coordenada (regional opcional) |
| `GET /api/puntos-venta?ruta=ESF-D-007` | puntos con coordenada, como GeoJSON (ruta opcional; sin ruta acepta `regional`) |
| `GET /api/rutas/{codigo_ruta}/recorrido?fecha=YYYY-MM-DD` | secuencia ordenada de un día real de esa ruta (sin `fecha` ni `mes`, usa el día con más puntos de toda la historia) |
| `GET /api/rutas/{codigo_ruta}/recorrido?mes=YYYY-MM` | igual, pero "el mejor día" se busca solo dentro de ese mes (404 honesto si la ruta no tiene datos ese mes) |
| `GET /api/ventas/por-ruta?mes=YYYY-MM` | venta real agregada por ruta ese mes |
| `GET /api/ventas/resumen?mes=YYYY-MM` | total del mes, tendencia vs. mes anterior, serie diaria (todas las rutas sumadas) |
| `GET /api/ventas/panorama?mes=YYYY-MM&regional=COSTA` | resumen de Ventas: total, variación (solo rutas con datos en ambos meses), tiendas con venta, ticket, serie de 12 meses y desglose por ruta con `conDatos` (un mes posterior al último archivo del distribuidor es "sin datos", no venta cero) |
| `GET /api/rutas/{codigo_ruta}/rutero` | día a día de la ruta, toda la historia cargada: `puntosProgramados` (real, `rutas_puntos`) + `ventaTotal`/`clientesConVenta` (real, tabla `ventas` por ruta+fecha_pedido) |
| `GET /api/rutas/{codigo_ruta}/paradas?fecha=YYYY-MM-DD` | paradas de un día: orden, cliente, y fecha de su visita anterior en esa misma ruta (real, `rutas_puntos`). 404 si esa ruta no tuvo rutero programado ese día exacto — no es una falla de conexión, ver `app/src/api.ts` (`SinDatosError`) |

Todos leen de vistas (definidas en `base_local.py`, con la misma lógica que las de
`supabase/migrations/`), no de las tablas directamente.

**Sobre `rutero`/`paradas`**: hasta el 2026-08-06 estos devolvían venta real por punto
(`rutas_puntos.sell_out_referencia`, la columna "SELL OUT" del propio Excel del rutero).
Se descartó por completo: se confirmó en vivo, en 4 rutas distintas, que esa columna
NUNCA es la venta real de una visita puntual en ningún mes — es una cifra fija por
cliente que se repite durante semanas/meses (un promedio de referencia que se actualiza
cada tanto). La venta real vive en la tabla `ventas` (`ruta_id` 100% poblado, auditada
fila por fila contra el Excel fuente real) — por eso `rutero` la cruza por fecha, y
`paradas` ya no expone venta por punto individual (ninguna fuente da eso de forma
confiable: ni `sell_out_referencia`, ni `ventas.cliente_id`, que solo resuelve ~79% por
NIT).

## Qué NO cubre todavía

`AlertsView` sigue siendo la única parte del frontend con datos de ejemplo. No hay
concepto de "alerta" real en el esquema — la tabla `alertas` existe pero nada la llena
todavía.

## Seguridad

No hay autenticación. La API está pensada para correr en el equipo de quien la usa
(`localhost`); no debe exponerse en una red pública, porque los endpoints devuelven datos
de clientes.
