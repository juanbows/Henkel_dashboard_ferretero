# Cargas incrementales

Cuando llega un archivo nuevo de Ruteros (o Ventas) que cubre solo una ruta/mes puntual
que todavía no está en Supabase — **no correr el pipeline completo**
(`supabase/etl/preparar_seed_centro.py` + `cargar_seed_centro.sql`). Ese pipeline hace
`truncate ... cascade` y reconstruye TODO desde cero a partir de TODOS los archivos que
haya en `Ruteros/CENTRO/` en ese momento. Si solo tenés el archivo nuevo (no los ~22 que
ya están cargados en producción), correrlo borra la data real de las demás rutas/meses.

## Qué hacer en su lugar

1. Ubicar el archivo donde el ETL lo espera: `Ruteros/CENTRO/<MES EN MAYÚSCULA>/` (ver
   `MESES_RUTEROS` en `preparar_seed_centro.py`).
2. Verificar en vivo contra Supabase (`supabase db query --linked`) que esa ruta/mes
   realmente no está cargada todavía — evita duplicados.
3. Leer el Excel con openpyxl y fijarse si las columnas calzan con lo que ya busca el
   ETL (`FECHA_EJECUCION`/`ORDEN_VISITA`/`SELL OUT` para formato SGI legacy) — algunos
   archivos sueltos traen nombres de columna ligeramente distintos (ej. "FECHA
   PROGRAMADA" en vez de "FECHA_EJECUCION") o sin columna de orden explícita (en ese
   caso, usar la posición de aparición de cada fila dentro de su fecha como
   `orden_visita`, mismo criterio que ya usa el ETL vía `_file_pos`).
4. Resolver `id_punto_sgi` → `cliente_id` contra la tabla `clientes` ya existente. Si
   todos los puntos del archivo ya son clientes conocidos, no hace falta crear clientes
   nuevos ni inventar coordenadas — si aparecen puntos nuevos, esa es una decisión
   aparte (necesitan coordenada real, no se debe geocodificar a ciegas).
5. Generar y ejecutar un `INSERT INTO rutas_puntos (...)` acotado exactamente a esa
   ruta+rango de fechas. Verificar antes y después: conteo total +N exacto, ninguna
   otra ruta/mes tocado.
6. Guardar el SQL del insert acá mismo, como `<fecha>_<descripcion>.sql` (sin NIT ni
   nombres — solo IDs internos, fechas y montos, no es sensible) y comitearlo. Ver
   `20260806_junio_esf-d-008.sql` como ejemplo de formato/nivel de detalle del
   comentario de cabecera.

**Importante**: si en algún momento se corre el pipeline completo (una reconstrucción
total intencional), estos inserts incrementales se pierden a menos que el Excel
original de cada uno también esté presente en `Ruteros/CENTRO/` en ese momento.
