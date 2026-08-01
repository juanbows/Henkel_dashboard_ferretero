# Hallazgos — export real de visitas SGI

**Fecha:** 2026-07-30
**Estado:** 🟢 Coordenadas recibidas, cruzadas y rectificadas. Alcance CENTRO (5 rutas activas de julio) queda con **100% de PDV con coordenada** (1.676 de 1.676) — los últimos 2 se geocodificaron el 2026-07-31 (`2362902` SONIA AREVALO queda confirmada en Medellín pese a estar en ruta CENTRO/ESF-D-009, el usuario validó que es correcto). Quedan 3 PDV del histórico ausentes del maestro (fuera de las 5 rutas activas, no bloquean). 🟢 Ventas sobre **solo `sell out.xlsx`**, ya rectificado. 🟢 Seed data para Supabase generado en `supabase/seed/` y los puntos que requerían decisión de negocio ya resueltos: vendedores fusionados, segmentación de potencial + corrección de NIT de Omar Sepúlveda, y la jerarquía de vendedores corregida (`MERCAIMPULSADOR → ASM Angela Castro → COORDINADOR Gerson Ramírez` — requirió una migración nueva, `20260731190000_agrega_rol_coordinador.sql`, para el rol `COORDINADOR` que no existía). 🟢 Loader (`supabase/etl/cargar_seed_centro.sql` + `.sh`) escrito y **probado de punta a punta contra un Postgres 16 real** con las 2 migraciones aplicadas (local, sin Docker): las 14 tablas cargan el 100% de sus filas con integridad referencial validada. Falta solo correrlo contra el Supabase real del proyecto — ver "El loader" en `supabase/seed/README.md`.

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

## El vacío que ya se cerró: coordenadas

A pesar del nombre de la carpeta ("sgi con coordenadas"), **ninguna de las 35 columnas de los CSV de visitas trae latitud/longitud**. Se revisó específicamente `CÓDIGO LOCALIZADOR` (el único campo que podría ser un código de geolocalización) y está vacío en las 127.042 filas, sin excepción.

**Decisión (2026-07-30, mañana):** no se simuló ni se geocodificó nada. Se pausó la importación y el mapa hasta recibir un archivo aparte con coordenadas reales.

**Actualización (2026-07-30, tarde):** llegó `coordenadas/PDV ADHESIVOS.xlsx` (11.630 PDV a nivel nacional, con `LATITUD`/`LONGITUD`). Se cruzó contra `ID PV` / `ID PUNTO VENTA` y se rectificó su calidad — detalle abajo.

## Cruce y rectificación de coordenadas (`coordenadas/PDV ADHESIVOS.xlsx`)

### Calidad del archivo en sí (11.630 filas, `ID PUNTO DE VENTA` como llave)

- **0 IDs nulos, 0 IDs duplicados** — es una llave 1:1 limpia, mejor que `id_punto_sgi`/`nit` en `clientes` (que sí tienen colisión conocida).
- **Bug sistemático de escala decimal:** `LATITUD`/`LONGITUD` no vienen como decimal sino con el punto corrido (ej. `10409301` en vez de `10.409301`; `-755061187` en vez de `-75.5061187`). Consistente con una coma decimal (formato es-CO) que se perdió al exportar/convertir a número. El número de dígitos varía fila a fila, así que no es un factor fijo de división.
  - **Corrección aplicada:** para cada valor, se busca el menor `k` tal que `|valor| / 10^k` caiga dentro del rango físico del eje (latitud < 15°, longitud < 85° en valor absoluto), y se reaplica el signo original. Validado luego contra el bounding box real de Colombia (`lat -4.5..13.5`, `lon -82..-66`).
- Tras aplicar la corrección, quedan 4 categorías de calidad:

| Categoría | Filas | % | Descripción |
|---|---:|---:|---|
| Usable directo | 11.280 | 97.0% | Escalado correctamente, cae dentro de Colombia |
| Usable con signo corregido | 21 | 0.18% | Longitud vino positiva (perdió el `-`); se corrigió mecánicamente |
| **Sentinel `200 / 200`** | 327 | 2.8% | Valor placeholder — no es una coordenada real, no "cerca del centro del mapa" |
| Corrupto (no recuperable) | 2 | 0.02% | Notación científica rota o valor incoherente para ambos campos |

Los 2 corruptos son `2169193` (CONSTRUEXITO LA 30, Yopal/Casanare — longitud llegó como texto `-5.35E+13`) y `2170712` (FERREQUIPOS BRISAS DE DIOS, Cartagena/Bolívar — longitud `-0.9972219`, fuera de rango; la latitud tampoco cuadra con Cartagena real). Ninguno de los dos cae en el alcance CENTRO.

### Cruce contra los universos de puntos de venta

| Universo | PDV | Usable | Sentinel (sin dato) | Corrupto | Ausente del maestro |
|---|---:|---:|---:|---:|---:|
| **Ruteros/CENTRO — 5 rutas activas hoy (alcance actual)** | **1.676** | **1.674 (99.88%)** | 2 (0.12%) | 0 | **0 (0.0%)** |
| SGI histórico, rutas ESF-D-007..011 (1.5 años) | 2.691 | 2.679 (99.55%) | 9 (0.33%) | 0 | 3 (0.1%) |
| SGI, `DIVISIÓN = CENTRO` (todas las rutas de la división, no solo las 5) | 2.985 | 2.961 (99.20%) | 21 (0.70%) | 0 | 3 (0.1%) |
| SGI nacional completo (6 divisiones) | 6.158 | 5.923 (96.18%) | 45 (0.73%) | 1 (0.02%) | 189 (3.1%) |

**Actualización (2026-07-31):** se geocodificaron a mano 24 de los 26 PDV sentinel del alcance CENTRO (usando `coordenadas/PENDIENTES_geocodificar_CENTRO.xlsx`). El alcance actual del proyecto (5 rutas activas) queda en **99.88% de cobertura real de coordenadas** — solo faltan 2 PDV. Esas mismas 24 correcciones también mejoran (sin resolver del todo) los universos más amplios de SGI histórico/división, que incluyen PDV de rutas CENTRO fuera de las 5 activas hoy.

Para el alcance actual del proyecto (las 5 rutas activas de CENTRO), el archivo de coordenadas cubre el **100% de los IDs** — ninguno está ausente.

**Riesgo de reuso de ID descartado:** se revisó si algún `ID PV` de Ruteros/CENTRO tiene nombres de negocio distintos e incompatibles a lo largo del histórico de visitas SGI (lo que indicaría que el ID fue reasignado a otro punto físico y su coordenada del maestro ya no aplica). **0 de 1.676 casos** — el join por `ID PV` es seguro en el alcance actual.

### Excepciones — alcance CENTRO (para resolver antes de importar)

**Resuelto (2026-07-31):** 24 de los 26 PDV sentinel se geocodificaron a mano (Google Maps, vía el Excel de trabajo) y se validaron dentro del bounding box de Bogotá/Sabana (`lat 3.8..5.2`, `lon -74.5..-73.8`) — todos pasaron. Nota menor sin acción requerida: `2363055` y `2363056` (direcciones vecinas, CR 26A ESTE 59-35 y 59-36) quedaron con coordenada idéntica — normal para casas contiguas, no es un error de captura.

**Quedan 2 PDV pendientes** (mismos que antes, dirección conocida, solo falta la coordenada):

| ID PV | Nombre | Ruta | Dirección |
|---:|---|---|---|
| 2362902 | SONIA AREVALO | ESF-D-009 | CL 18C 11B 20 |
| 2363264 | JORGE ELIECER PABON RODRÍGUEZ | ESF-D-009 | DG 52Z SUR 74 09 |

Los dos son de la ruta ESF-D-009, igual que 17 de los 24 ya resueltos — sigue valiendo la pena revisar si esa ruta tuvo un problema puntual de captura en SGI.

**3 PDV del histórico SGI (rutas 007-011) que no aparecen en el maestro de coordenadas en absoluto:** `2309404` (DERLY MAGALLY ECHEVERRY), `2325713` (CESAR ALFONSO ROJAS), `2349576` (PARROQUIA LA SAGRADA PASION). Ninguno está en el rutero activo de julio (0 ausentes ahí), así que no bloquean el mapa inicial — pero sí bloquean tener el histórico completo de esas rutas.

**1 PDV en alcance con signo de longitud recuperado:** `2168869` FERRETERIA GUTIERREZ (Bogotá) — `lon_raw=7420601347` escala a `+74.206...`, corregido a `-74.206...`. Ya incluido en el 98.4% usable de la tabla de arriba.

### Hallazgo aparte: los 5 archivos de `Ruteros/CENTRO/` no comparten esquema

Se asumía (ver commit `bb43b5f`) que los 5 Rutero son estructuralmente idénticos. No lo son:

- **Nombre de hoja:** `RUTERO ESF 007` usa `Rutro SGI` (sin la "e"); 008-011 usan `Rutero SGI`.
- **Columnas:** 007 no tiene `GESTIONADO`. 010 no tiene columna de código de ruta en absoluto y renombra `FECHA_EJECUCION`→`Fecha ejecucion`, `ORDEN_RUTA`→`Consecutivo`. 011 agrega `DUPLICIDAD` y usa `Fecha_ejecucion`/`Orden`.
- La única columna 100% estable en los 5 archivos es `ID PUNTO VENTA` (por suerte, la llave que necesitábamos para este cruce).

**Implicación para el pipeline de importación:** no se puede leer por nombre de hoja fijo ni asumir el mismo orden/nombre de columnas entre los 5 Ruteros. Hay que resolver por posición de hoja (la primera siempre es la de SGI) y derivar el código de ruta del nombre de archivo, no de una columna.

## Ventas (sell-out) — rectificación previa a la ingesta

**Decisión (2026-07-31):** el módulo de ventas se construye únicamente sobre `Ventas/sell out.xlsx`. `gestionado.xlsx` se eliminó del repo — cualquier hallazgo previo basado en ese archivo (incluido el comentario de "hasta 5.5% de colisión en NIT" en el esquema de Supabase) queda obsoleto y debe revisarse cuando se toque el esquema, porque ese archivo ya no es una fuente de datos activa.

### Corrección de un hallazgo propio: los "duplicados" no eran lo que parecían

Un primer chequeo con una llave estrecha (NIT + producto + fecha + cantidad) marcó **20.904 filas (44%)** como duplicadas en las 47.272 filas de `sell out` de las 5 rutas CENTRO — una cifra alarmante. Al verificar comparando la fila completa (las ~40 columnas, no solo 4), la cifra real es **1.971 filas de más (4.2%), en 1.800 grupos**. La falsa alarma inicial pasó porque el 100% de las filas de CENTRO son del tipo `ANALISIS = 'DISTRIBUIDOR'` (venta indirecta), que deja vacías las columnas de venta directa (`CANTIDAD VENDIDA`, `$ SUG UND.`, etc.) — muchas filas distintas compartían `None` en esos 4 campos sin ser la misma venta. Corregido: sí hay que deduplicar antes de importar, pero al 4.2%, no al 44%.

### `ID PUNTO = 0` en el 100% de las filas de CENTRO — el cruce va por NIT

Igual que se documentó antes, `sell out` no trae `ID PUNTO` utilizable. Sí trae `NIT` al 100% (0 nulos, 0 ceros) en CENTRO. Se construyó un puente NIT ↔ `ID PUNTO VENTA` desde `Ruteros/CENTRO/` (hoja SGI, no la manual): **1.676 NIT ↔ 1.676 ID, 0 colisiones en cualquier dirección** — un resultado mucho más limpio que el comentario legado del esquema. También existe una hoja "Rutero Manual" en cada archivo de Ruteros con 459 NIT adicionales (sin `ID PUNTO VENTA`, o sea sin coordenada) que no se solapan en absoluto con los 1.676 de la hoja SGI — son clientes/prospectos distintos.

### El hueco real: ~37-49% de los NIT de sell-out no cruzan contra ningún PDV conocido

| Ventana temporal (sell-out, 5 rutas CENTRO) | NIT distintos | Cruzan (Ruteros + Rutero Manual) | Sin cruce |
|---|---:|---:|---:|
| Histórico completo (2024–2026) | 3.283 | 1.665 (50.7%) | 1.618 (49.3%) |
| Todo 2026 (ene–jul) | 2.015 | 1.235 (61.3%) | 780 (38.7%) |
| Solo julio 2026 (mes vigente) | 546 | 342 (62.6%) | 204 (37.4%) |

Se probó si era un problema de formato de NIT (dígito de verificación incluido/excluido) quitando el último dígito de ambos lados: solo recuperó 16 de 245 casos en julio — **no es un problema de formato, es una diferencia real de universos**. Incluso en el mes vigente, poco más de un tercio de los clientes que reportan venta por sell-out no tienen hoy un punto de venta identificable con coordenada. Esas ventas se pueden importar igual (`ventas.cliente_id` ya es nullable en el esquema, pensado justo para esto: *"sell out no siempre resuelve el punto"*), pero no aparecerán en el mapa ni en vistas por PDV — solo en agregados por ruta.

**Pendiente de decisión de negocio, no de código:** ¿ese 37-38% son clientes reales fuera de las 5 rutas activas (otra ruta de la división CENTRO, o de otra división), clientes nuevos que Ruteros aún no registró, o basura de captura? No se puede resolver con más cruces automáticos — falta contexto de negocio.

### Segmentación de potencial de los NIT sin cliente conocido (2026-07-31, retomada)

**Decisión de producto:** el mapa/rutero solo muestra las 5 rutas activas de CENTRO. Los clientes de `sell out` que no cruzan contra ningún PDV conocido no se mapean, pero sí se analizan aparte para decidir cuáles podrían valer la pena agregar a una ruta.

**Recalculado sobre el `ventas.csv` final** (ya deduplicado y filtrado, el que de verdad se va a cargar — ver `supabase/seed/`), no sobre el `sell out` crudo como el primer intento. El universo de NIT sin cliente subió de 1.593 a **1.821** al pasar del cruce amplio (Ruteros + Rutero Manual) al cruce real que usa `ventas.cliente_id` (solo contra `clientes.csv`, los 1.676 del rutero activo) — es la cifra consistente con lo que realmente va a la base de datos.

**Metodología (RFM simplificado, heurística — no un modelo certificado):** por NIT, valor total acumulado (`valor_venta_general`), meses distintos con compra y recencia respecto a julio 2026. Corte de "valor alto" = mediana del grupo.

| Segmento | Regla | NIT | % |
|---|---|---:|---:|
| **ALTO potencial** | compró en los últimos 6 meses Y valor ≥ mediana | 507 | 27.9% |
| MEDIO potencial | recencia ≤ 12 meses con valor o frecuencia decente | 1.021 | 56.1% |
| BAJO / posible ruido | >1 año sin comprar Y una sola transacción de bajo valor | 293 | 16.1% |

Archivo completo: `supabase/seed/_ventas_clientes_potenciales.csv` (1.821 filas, ya excluye `NIT 1` = "CLIENTE MOSTRADOR NC", el cajón genérico de cliente de mostrador sin NIT real).

**Corrección aplicada (2026-07-31):** el "posible duplicado de identidad" que quedó anotado aquí (`NIT 80796756` vs `NIT 807967566`, mismo nombre "Omar Eduardo Sepulveda Florez") era real — confirmado por el usuario. El NIT correcto es `807967566`, asignado a **ESF-D-010**; las 58 filas que traían el NIT mal digitado se consolidaron ahí (`NIT_CORRECTIONS` en `supabase/etl/preparar_seed_centro.py`). Ahora es un solo registro con **$135.872.362** acumulados — el de mayor valor de todo el ALTO potencial.

**Advertencia pendiente:** **329 de los 507 ALTO potencial (65%) siguen concentrados en ESF-D-007** — menos extremo que el primer cálculo (84%) pero sigue siendo la mayoría. Varios son empresas (SAS/LTDA) con montos de decenas de millones de pesos, más parecidas a cuentas mayoristas/corporativas que a la ferretería de barrio que visita este canal puerta a puerta. Sigue pendiente confirmar con negocio si esa concentración es real o un artefacto de `CODIGO DE RUTA`, y si esas cuentas ya se atienden por otro canal.

**Top 10 candidatos de ALTO potencial:**

| NIT | Nombre | Ruta | Valor acumulado | Meses activo | Última compra |
|---:|---|---|---:|---:|---|
| 807967566 | Omar Eduardo Sepulveda Florez | ESF-D-010 | $135.872.362 | 23 | hace 1 mes |
| 901687228 | PVC PREMIUM R&C S.A.S | ESF-D-007 | $77.835.602 | 17 | hace 5 meses |
| 9015804704 | Importceramicas Sas | ESF-D-010 | $62.375.731 | 19 | hace 1 mes |
| 901788713 | FÁBRICA DE GUARDAESCOBAS JA S.A.S. | ESF-D-007 | $60.954.770 | 9 | hace 6 meses |
| 79572528 | JAIRO ENRIQUE MURCIA GARCIA | ESF-D-007 | $59.939.208 | 16 | hace 6 meses |
| 900624794 | COMERCIALIZADORA FERREO TOOLS SAS | ESF-D-007 | $52.402.754 | 9 | hace 5 meses |
| 900624794 | COMERCIALIZADORA FERREO TOOLS SAS | ESF-D-007 | $52.402.754 | 9 | hace 5 meses |
| 830513546 | SUMINISTROS Y DISTRIBUCIONES OSORIO SAS | ESF-D-007 | $30.346.242 | 10 | hace 4 meses |
| 901225657 | SU PUNTO FERRETERO S.A.S. | ESF-D-007 | $28.099.306 | 14 | hace 1 mes |
| 9019571281 | Saqqara Distribuidora Ferretera S.A.S | ESF-D-010 | $27.537.876 | 6 | hace 1 mes |

Nota menor aparte: el campo `CIUDAD` de `sell out` tiene variantes de captura para el mismo lugar (`BOGOTÁ`, `Bogota`, `BOGOTÁ D.C.`, `BOGOTA DC MARTIRES`...) — normalizar antes de agrupar por ciudad en cualquier reporte.

## Próximos pasos

1. ~~Cruzar el archivo de coordenadas contra `ID PV` / `ID PUNTO VENTA`~~ — hecho.
2. ~~Geocodificar los PDV sentinel del alcance CENTRO~~ — hecho, 24 de 26 (quedan 2).
3. Decidir el tratamiento del ~37-38% de NIT de `sell out` sin cruce (ver sección de Ventas arriba) antes de fijar cómo se calculan los agregados de ventas por ruta.
4. Construir el pipeline de importación real hacia las tablas ya creadas en Supabase (`clientes`, `rutas`, `vendedores`, `asignaciones_ruta`, `rutas_puntos`, `visitas`, `ventas`):
   - Aplicar la corrección de escala decimal + signo documentada arriba a `LATITUD`/`LONGITUD` antes de insertar en las columnas `geometry(Point, 4326)`.
   - Manejar la inconsistencia de esquema de `Ruteros/CENTRO/` (hoja por posición, ruta por nombre de archivo).
   - Remapear el catálogo real de `ESTADO` (SGI) contra el CHECK constraint de `visitas.resultado`, ampliándolo o agregando tabla de motivos — pendiente desde el hallazgo anterior.
   - Deduplicar las 1.971 filas 100%-idénticas de `sell out` antes de cargar `ventas`.
   - Unir `ventas` a `clientes` por NIT (no por `ID PUNTO`, que en `sell out` es inútil); dejar `cliente_id` en `null` para el NIT sin cruce en vez de inventar un punto.
   - Revisar/quitar el comentario de "colisión de NIT 5.5%" en la migración de Supabase — estaba basado en `gestionado.xlsx`, que ya no es fuente de datos.
5. Implementar el componente de mapa (MapLibre GL JS) sobre datos reales: carga de puntos, marcadores, zoom, capas, clustering y rutas — ver el mockup ya generado en `Design UI Mockup/`.
