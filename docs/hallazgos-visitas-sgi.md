# Hallazgos — export real de visitas SGI

**Fecha:** 2026-07-30
**Estado:** 🟢 Coordenadas recibidas, cruzadas y rectificadas. Alcance CENTRO (5 rutas activas de julio) queda con **100% de PDV con coordenada** (1.676 de 1.676) — los últimos 2 se geocodificaron el 2026-07-31 (`2362902` SONIA AREVALO queda confirmada en Medellín pese a estar en ruta CENTRO/ESF-D-009, el usuario validó que es correcto). Quedan 3 PDV del histórico ausentes del maestro (fuera de las 5 rutas activas, no bloquean). 🟢 Ventas sobre **solo `sell out.xlsx`**, ya rectificado. 🟢 Seed data para Supabase generado en `supabase/seed/` y los puntos que requerían decisión de negocio ya resueltos: vendedores fusionados, segmentación de potencial + corrección de NIT de Omar Sepúlveda, y la jerarquía de vendedores corregida (`MERCAIMPULSADOR → ASM Angela Castro → COORDINADOR Gerson Ramírez` — requirió una migración nueva, `20260731190000_agrega_rol_coordinador.sql`, para el rol `COORDINADOR` que no existía). 🟢 Loader (`supabase/etl/cargar_seed_centro.sql` + `.sh`) escrito y **probado de punta a punta contra un Postgres 16 real** con las 2 migraciones aplicadas (local, sin Docker): las 14 tablas cargan el 100% de sus filas con integridad referencial validada. Falta solo correrlo contra el Supabase real del proyecto — ver "El loader" en `supabase/seed/README.md`.

**Actualización (2026-08-04):** el usuario amplió `Ruteros/CENTRO/` de solo julio a un histórico febrero-julio 2026 (agosto se recibió pero se ignora por ahora) — ver la sección "Ruteros ampliado — 6 meses" más abajo para el análisis completo (dos formatos de origen incompatibles, hueco real de ESF-D-007 en junio, hoja "Felipe Castaño" ignorada por instrucción del usuario). 🟢 Los **346 PDV nuevos** que aporta ese histórico (no incluidos en los 1.676 de julio) ya quedan con **100% de coordenada real**: 156 desde su propio archivo, 189 cruzando contra `coordenadas/PDV ADHESIVOS.xlsx`, y el último (`2309404`) geocodificado a mano por el usuario — sin necesidad de ninguna API externa.

**Actualización (2026-08-04, tarde):** `preparar_seed_centro.py` ya se extendió y corrió con el histórico completo febrero-julio 2026 + ESF-D-012 (agosto sigue ignorado). `clientes` pasó de 1.676 a **2.017**, `rutas` de 5 a **6**, con **0% sin coordenada** y **0 filas huérfanas** de integridad referencial. Se descubrió en el camino un segundo ASM real (`CAMILO CORTÉS`, ESF-D-012, distinto de Angela Castro) y dos particularidades propias del archivo del papelero (sin `NIT`, sin `CONSECUTIVO`). Detalle completo de qué cambió y cada hallazgo nuevo en `supabase/seed/README.md`, sección "Ampliación a histórico febrero-julio 2026 + ESF-D-012".

🟢 **Migración a Supabase real completada (2026-08-04, noche).** Loader corrido contra la base real: primera corrida dejó `ventas` con 48.829 filas en vez de 45.248 (duplicados reales, no falsa alarma — verificado comparando un grupo específico contra el CSV fuente con NIT: 19 filas reales vs 33 en la base). Causa: `ventas` es la única tabla del esquema sin llave natural real, y el anti-join de una corrida previa no fue suficiente para evitar la duplicación. Se vació toda la base del alcance CENTRO (`truncate ... restart identity cascade`) y se recargó limpia de cero. Conteos finales verificados: `clientes` 2.017, `rutas` 6, `vendedores` 19, `asignaciones_ruta` 14, `rutas_puntos` 12.238, `visitas` 34.751, `ventas` 45.248 — todos exactos contra el CSV, 0 clientes sin coordenada, hueco de ESF-D-007 en junio preservado (0 filas).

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

**Resuelto (2026-07-31), corrección de una inconsistencia de este documento:** esta sección seguía diciendo "quedan 2 PDV pendientes" (2362902 SONIA AREVALO, 2363264 JORGE ELIECER PABON RODRÍGUEZ) pero ese texto no se actualizó cuando el resumen de arriba ya registraba su resolución. **Verificado ahora contra `supabase/seed/clientes.csv` y `MANUAL_COORDS` en `preparar_seed_centro.py`: los dos ya tienen coordenada real y están cargados** (`2362902` → `6.22191603289979, -75.5631531631694`; `2363264` → `4.59431968205175, -74.1731360188977`). No falta nada de los 26 sentinel originales del alcance CENTRO.

**3 PDV del histórico SGI (rutas 007-011, universo de 1.5 años) que no aparecen en el maestro de coordenadas en absoluto:** `2309404` (DERLY MAGALLY ECHEVERRY), `2325713` (CESAR ALFONSO ROJAS), `2349576` (PARROQUIA LA SAGRADA PASION). Ninguno está en el rutero activo de julio (0 ausentes ahí). De los tres, solo **`2309404` aparece dentro del alcance actual** (Ruteros feb-jul 2026, ruta ESF-D-009/Carlos Ruiz — ver sección de rectificación de agosto 2026-08-04 más abajo); los otros dos (`2325713`, `2349576`) pertenecen al histórico SGI más amplio (1.5 años) que no se está cargando todavía, no bloquean el alcance de este momento.

**Dirección real de `2309404`** (consistente en las 4 hojas donde aparece — feb, mar, abr, may, siempre en la ruta de Carlos Ruiz/009, la misma ruta con 0% de coordenadas propias utilizables): `DERLY MAGALLY ECHEVERRY`, NIT `397263454`, dirección `TV 11A # 10-51`, zona "PATIO BONITO Y SIBATÉ" (Sibaté, Cundinamarca, al sur de Soacha).

**Resuelto (2026-08-04):** el usuario geocodificó `2309404` a mano — `4.49332622097514, -74.26041797638653` (cae dentro de Sibaté, consistente con la dirección). Agregado a `MANUAL_COORDS` en `preparar_seed_centro.py`. Con esto, el 100% de los 346 PDV nuevos de Ruteros feb-jul quedan con coordenada real.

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

## Ruteros ampliado — 6 meses (FEBRERO a JULIO 2026), recibido 2026-08-04

**Estado:** 🟡 Solo análisis, nada tocó el ETL ni Supabase todavía (instrucción explícita: "cárgalas y analízalas antes de mandarlas al supabase"). El alcance sigue siendo CENTRO; el "papelero" es simplemente la ruta **ESF-D-012** (Daniela Chaparro) — no es un canal distinto, se etiqueta "012" en la UI como cualquier otra ruta.

El usuario subió `Ruteros/CENTRO/{FEBRERO,MARZO,ABRIL,MAYO,JUNIO,JULIO}/`, 23 archivos `.xlsx`, extendiendo el histórico de solo julio a 6 meses. Los nombres de pestaña dentro de los archivos son frecuentemente viejos/copiados de un mes a otro (ver más abajo) — **la fecha real (`FECHA DE EJECUCIÓN`/`FECHA_EJECUCION`) es la única fuente de verdad sobre el período**, nunca el nombre de carpeta, archivo u hoja.

### Dos formatos incompatibles, separados en el tiempo, no mezclados dentro de un mes

| Período | Rutas 007/008/009/010/011 | Papelero (012) |
|---|---|---|
| FEBRERO – MAYO | Formato **ampliado** (`ID REGISTRO`, `ID CLIENTE`, `CANAL`, `SUB CANAL`, `LATITUD`/`LONGITUD`, `ESTADO` numérico) | Formato ampliado |
| JUNIO – JULIO | Formato **SGI legacy** (`FECHA PROGRAMADA`, `GESTIONADO`, `SELL OUT`, sin lat/lon) — el mismo que ya procesa `preparar_seed_centro.py` | Formato ampliado |

Buena noticia: **junio y julio no traen ningún formato nuevo** — son estructuralmente el mismo tipo de archivo (`Rutero SGI` / `Rutero Manual` / `Depurar` / `TD`) que el ETL ya sabe leer. Solo febrero-mayo (5 rutas ferreteras, no el papelero) requieren un lector nuevo si se quiere incorporar ese histórico.

Dentro de febrero-mayo, el "archivo combinado ultimo" fue perdiendo rutas con el tiempo: FEBRERO trae 007/008/009/010/011 + una hoja extra en un solo archivo; MARZO y ABRIL separan 008 (Alexis Gaona) en archivo propio y dejan 007/009/010/011 combinados; MAYO mantiene la misma separación. A partir de junio el combinado desaparece del todo y cada ESF vuelve a tener su propio archivo (formato SGI).

### Nombres de hoja mienten — pero las fechas confirman el período real

Ejemplos verificados leyendo `FECHA DE EJECUCIÓN` fila por fila, no el nombre de la pestaña:

| Archivo (carpeta) | Nombre de hoja | Fechas reales dentro |
|---|---|---|
| `RUTERO ABRIL 2026 ALEXIS GAONA.xlsx` (ABRIL) | `MARZO ALEXIS GAONA` | abril 2026 (confirmado por carpeta y contenido) |
| `RUTERO MAYO PAPELERO 2026 DANIELA CHAPARRO.xlsx` (MAYO) | `MARZO DANIELA CHAPARRO` | mayo 2026 |
| `RUTERO JUNIO PAPELERO 2026 DANIELA CHAPARRO.xlsx` (JUNIO) | `MARZO DANIELA CHAPARRO` | **junio 1 – junio 27, 2026** (confirmado, el nombre de hoja es puro copy-paste heredado) |
| `RUTERO JULIO PAPELERO 2026 DANIELA CHAPARRO.xlsx` (**carpeta JULIO**) | `AGOSTO DANIELA CHAPARRO 0012` | **agosto 1 – agosto 31, 2026** — esta vez la hoja sí dice la verdad, pero **la carpeta está mal**: es el rutero de agosto del papelero, archivado en julio por error. |

**Acción pendiente para el usuario:** el archivo de papelero de agosto está en la carpeta equivocada. Cuando se vaya a cargar julio real del papelero, confirmar si existe en otro lado o si ese mes quedó sin registrar.

### El hueco real: ESF-D-007 no tiene ningún archivo en JUNIO

Confirmado — no es un problema de nombre ni de hoja, simplemente no existe el archivo. `JUNIO/` solo trae 008, 009, 010, 011 y el papelero. Esto también encaja con una historia de rotación de personal en 007 que ya se ve en los nombres de hoja: **FEBRERO** = María Fernanda Palacios, **MARZO/ABRIL** = hoja literalmente llamada `VACANTE 007` (sin asesor asignado), **MAYO** = Freddy Alexis Cepeda, **JUNIO** = sin archivo. Es una pregunta de negocio (¿la ruta estuvo vacante también en junio, o el archivo simplemente no se generó/subió?), no algo que se resuelva con más cruces de datos.

También, en JUNIO las rutas SGI (008-011) solo cubren del **18 al 30 de junio** (fechas capturadas como texto `'2026-06-18'`, no como fecha nativa de Excel) — la primera mitad del mes no está en estos archivos.

### `LATITUD`/`LONGITUD` en el formato ampliado: usables solo parcialmente, y con un artefacto de corrupción real

Antes de asumir que este formato resuelve la geocodificación gratis, se escanearon las 18 hojas de febrero-mayo comparando cada valor de `LATITUD` contra un rango plausible para Colombia (-5° a 15°):

| Mes | Hoja | Filas | Plausible | **Corrupto** | Vacío |
|---|---|---:|---:|---:|---:|
| FEBRERO | María Fernanda Palacios 007 | 423 | 243 (57%) | 132 (31%) | 48 |
| FEBRERO | Sandra Patricia Saavedra 010 | 372 | 220 (59%) | 93 (25%) | 59 |
| FEBRERO | **Carlos Ruiz 009** | 503 | **0 (0%)** | 0 | 503 |
| FEBRERO | Alexis Gaona 008 | 403 | 294 (73%) | 10 (2%) | 99 |
| FEBRERO | Sebastian Tobaria 011 | 394 | 275 (70%) | 42 (11%) | 77 |
| MARZO/ABRIL | Vacante 007 | 386 | 195 (51%) | 147 (38%) | 44 |
| MARZO | Carlos Ruiz 009 | 470 | **0 (0%)** | 21 | 449 |
| ABRIL | Carlos Ruiz 009 | 428 | **0 (0%)** | 21 | 407 |
| MAYO | Freddy Alexis Cepeda 007 | 340 | 195 (57%) | 99 (29%) | 46 |
| MAYO | Carlos Ruiz 009 | 428 | **0 (0%)** | 21 | 407 |

Agregado sobre las 18 hojas (6.992 filas): **46.5% coordenada plausible, 17% corrupta, 36.6% vacía.** La ruta **009 (Carlos Ruiz) no tiene ni una sola coordenada usable en ningún mes de febrero a mayo** — el formato ampliado no sirve como fuente de geocodificación para esa ruta.

**La causa del "corrupto" no es azar, es un error de fórmula copiada en el archivo fuente.** Ejemplo real (fila de `SURTIDOR FERRETERO SAN JOSE S.A.S.`, mayo, Freddy Alexis Cepeda 007):

| Columna | Valor | Columna cuyo valor real es este |
|---|---|---|
| `NIT` (correcta) | 900629130 | — |
| `CANAL` | 900629130 | copia de `NIT` |
| `LATITUD` | 900629130 | copia de `NIT` |
| `PROMEDIO $ SELL OUT` (correcta) | 187322.44 | — |
| `SUB CANAL` | 187322.44 | copia de `PROMEDIO $ SELL OUT` |
| `LONGITUD` | 187322.44 | copia de `PROMEDIO $ SELL OUT` |
| `BARRIO` (correcta) | MARTIRES | — |
| `CICLO FIN` / `MINUTOS MES` | MARTIRES | copia de `BARRIO` |
| `DIRECCION` (correcta) | CL 1 H 29 53 | — |
| `TIPO DE CIUDAD` | CL 1 H 29 53 | copia de `DIRECCION` |

Es decir: para un subconjunto de filas (los mismos 19 PDV que se repiten 2 veces cada uno = 38 filas en esta hoja), varias columnas quedaron apuntando al valor de otra columna en vez del suyo propio — probablemente una fórmula de referencia relativa mal copiada en el Excel original. **Donde `LATITUD`/`LONGITUD` están corruptas, `CANAL`/`SUB CANAL` también lo están (misma fila, mismo bug)** — no son fallas independientes.

**Conclusión práctica:** cualquier importación desde el formato ampliado debe filtrar `LATITUD`/`LONGITUD` por rango plausible (ej. lat entre -5 y 15, lon entre -85 y -65) antes de confiar en ellas, y descartar `CANAL`/`SUB CANAL` de esas mismas filas. Aun con el filtro, la cobertura real de coordenadas de este formato (~46%) es menor que la que ya se logró para las 5 rutas activas de julio (100%, vía el archivo de coordenadas manual).

`ESTADO` en este formato tampoco es el catálogo rico de texto que trae el export de visitas SGI (`OK`, `PDV CERRADO`, etc.) — aquí es un simple `1` (217 filas) / vacío (123 filas), probablemente "ejecutada" vs. "no ejecutada/futura". Si se quiere el detalle de motivo de no-visita para este período, no está en esta columna.

### La hoja suelta "FELIPE CASTAÑO ESPECIALISTA APL" (FEBRERO)

Dentro del combinado de febrero hay una sexta hoja que no corresponde a ninguna de las 5 rutas activas: 28 filas, fechas reales de febrero 2026 (2 al 28), asesor "ANDRES FELIPE CASTAÑO". Columnas mínimas (`ID PUNTO VENTA`, `PUNTO VENTA`, `FECHA DE EJECUCION`, `DIRECCION`...), sin lat/lon poblado en la muestra revisada. Parece una lista de visitas puntuales de un especialista (posiblemente aplicador/mercaimpulsador de apoyo, no un ASM de ruta) — no encaja en el modelo de las 5 rutas y no debería tratarse como una sexta ruta sin confirmar con negocio qué es "APL".

### Cruce de universo: ¿son los mismos PDV o hay rotación?

Se extrajeron todos los `ID PUNTO VENTA` únicos de los 23 archivos nuevos (2.022 en total) y se compararon contra los 1.676 ya cargados en Supabase (`supabase/seed/clientes.csv`, natural key `id_punto_sgi`):

- **Los 1.676 ya cargados aparecen el 100% dentro de los 6 meses nuevos** — nada del histórico se perdió ni quedó huérfano.
- **346 `ID PUNTO VENTA` nuevos** (17% más) no estaban en la carga original de julio — en parte porque el papelero (012) nunca se había cargado, en parte por rotación real de PDV en los otros meses.

Esto confirma que ampliar el histórico es aditivo, no destructivo: no hay que revalidar los 1.676 existentes, solo decidir qué hacer con los 346 nuevos (¿cargarlos ya, o esperar a que aparezcan también en julio/agosto para confirmar que siguen activos?).

### Decisiones de negocio (resueltas 2026-08-04)

1. **ESF-D-007 en junio:** confirmado por el usuario — la ruta quedó vacante ese mes (sin asesor asignado). Se deja el hueco tal cual, no es un archivo faltante por error.
2. **Hoja "FELIPE CASTAÑO ESPECIALISTA APL":** se ignora por instrucción del usuario. No se modela como ruta ni se incorpora al pipeline.
3. **Papelero de agosto en la carpeta de julio:** corregido por el usuario — el archivo se movió a `AGOSTO/` y ahora hay un `RUTERO JULIO PAPELERO ... OK.xlsx` verificado con fechas reales de julio (2026-07-01 al 2026-07-30, 443/443 filas) en la carpeta correcta.
4. **Agosto (el nuevo tercer formato):** se ignora por ahora. El usuario confirmó que los Excel están subidos pero todavía no hay información/decisión sobre ese mes — no se toca hasta nueva instrucción.
5. **Alcance del histórico a incorporar:** el usuario pidió dejar útil en la página todo el histórico de Ruteros cargado este año (febrero-julio, sin agosto), con la coordenada de cada punto rectificada contra SGI y el maestro de coordenadas *antes* de considerar geocodificar nada nuevo — ver el cruce completo en la siguiente sección. Esto responde de facto los dos puntos que quedaban abiertos (346 PDV nuevos, formato ampliado feb-mayo).

### Rectificación de coordenadas para los 346 PDV nuevos — antes de considerar geocodificación externa (2026-08-04)

Instrucción del usuario: antes de geocodificar nada, cruzar contra lo que ya se tiene (SGI + la base maestra de coordenadas) y solo entonces medir el volumen real que quedaría pendiente, para decidir si hace falta una API externa.

**El export de visitas SGI (`sgi/VISITAS_*.csv`, 127.042 filas) no tiene ninguna columna de coordenada** (ya documentado arriba, en "El vacío que ya se cerró") — no aporta nada a este cruce, solo sirve para `ID PV`/dirección/barrio.

**La base maestra sí es `coordenadas/PDV ADHESIVOS.xlsx`** (11.630 PDV a nivel nacional, ya rectificado en la sección anterior de este documento: bug de escala decimal con `k` variable, 327 sentinel `200/200`, 1 corrupto). Es la misma fuente que ya dejó el alcance de julio en 100% de cobertura.

**Cruce de los 346 PDV nuevos (Ruteros feb-jul, sin agosto) contra ambas fuentes, en este orden de prioridad:**

1. ¿La propia hoja Ruteros (formato ampliado) trae una `LATITUD`/`LONGITUD` propia y plausible (dentro de lat -5..15, lon -85..-65)? → **156 resueltos así.**
2. Si no, ¿aparece en `PDV ADHESIVOS.xlsx` con una coordenada usable (no sentinel, no corrupta) tras aplicar la corrección de escala? → **189 resueltos así.**
3. Lo que no cae en ninguno de los dos casos anteriores → **1 solo PDV sin resolver: `2309404` (DERLY MAGALLY ECHEVERRY)** — que además ya estaba identificado desde el hallazgo anterior como uno de los 3 PDV del histórico SGI ausentes del maestro por completo (línea "3 PDV del histórico SGI... que no aparecen en el maestro").

| Fuente de resolución | PDV | % |
|---|---:|---:|
| Coordenada propia del archivo (ampliado, ya plausible) | 156 | 45.1% |
| Cruce contra `PDV ADHESIVOS.xlsx` (maestro nacional) | 189 | 54.6% |
| **Sin resolver — requeriría geocodificación nueva** | **1** | **0.3%** |
| **Total PDV nuevos** | **346** | 100% |

**Conclusión:** el volumen real que necesitaría una API de geocodificación es **1 dirección**, no 346. A ese volumen, no se justifica integrar Google Maps Geocoding API (ni ninguna otra API paga/con límite de cuota) — se resuelve igual que los 26 PDV sentinel de julio: geocodificación manual puntual (buscar la dirección, confirmar contra el bounding box de Bogotá/Sabana). Se intentó verificar el precio/cuota gratuita vigente de Google Maps Platform para dejar constancia por si el volumen crece en el futuro (más divisiones, más meses), pero la búsqueda web no estuvo disponible en el momento de este análisis — si en algún momento el volumen real supera unas pocas decenas de puntos por mes, vale la pena revisar el costo actual antes de decidir, no asumir que sigue igual a lo que se conocía en 2025.

**Resuelto (2026-08-04):** el usuario geocodificó `2309404` a mano (`4.49332622097514, -74.26041797638653`, dentro de Sibaté) y se agregó a `MANUAL_COORDS`. **Los 346 PDV nuevos quedan con 100% de cobertura real de coordenadas**, sin haber llamado ninguna API externa.

**Plan de almacenamiento propuesto:** no hace falta un mecanismo nuevo. Se resuelve con el mismo patrón que ya usa `preparar_seed_centro.py` (diccionario `MANUAL_COORDS` para casos puntuales geocodificados a mano + el cruce contra el maestro ya implementado para julio) extendido a los 346 PDV nuevos, escribiendo el resultado al mismo `clientes.csv` de siempre. No se requiere ninguna tabla ni columna nueva en Supabase.

## Ruteros de AGOSTO — un tercer formato, distinto de los dos anteriores (recibido 2026-08-04)

El usuario agregó `Ruteros/CENTRO/AGOSTO/` (5 rutas + papelero). **Fechas verificadas y correctas:** las 5 rutas cubren el 3 al 31 de agosto de 2026 en la hoja `SGI` (100% de filas con fecha parseable en las 5), y el papelero cubre el 1 al 31 de agosto completo (497/497 filas). También apareció una carpeta `ENERO/` vacía (sin archivos todavía) — no requiere acción.

**Este NO es ninguno de los dos formatos ya documentados** (ni el "SGI legacy" de junio/julio, ni el "ampliado" de febrero-mayo). Columnas reales de la hoja `SGI` (ejemplo, `RUTERO 008 - AGOSTO.xlsx`):

```
ID PDV, Cliente, Nombre, Direccion, Barrio, Telefono, ZONA, FECHA, PLAN 2026, PLAN 2025,
VENTA 2026, VENTA 2025, CONSECUTIVO, Cant meses 2026, INSTANTANEOS, MONTAJE, PVC,
REPARADORES, SELLADORES, OBSERVACIONES
```

Diferencias clave frente a los formatos anteriores:

- **No trae `NIT`.** La única llave de cliente es `ID PDV`.
- **No trae `LATITUD`/`LONGITUD`.** Cero coordenadas en este formato — para agosto, la geocodificación tiene que salir de otro lado (el maestro ya cargado, por `ID PDV`).
- **No es un rutero de visita día a día** en el sentido de los anteriores (no tiene `FECHA DE EJECUCION` por visita puntual con orden de parada) — mezcla `FECHA` con columnas de **plan y venta anual** (`PLAN 2026`, `PLAN 2025`, `VENTA 2026`, `VENTA 2025`) y columnas de **categoría de producto** (`INSTANTANEOS`, `MONTAJE`, `PVC`, `REPARADORES`, `SELLADORES`) que no habíamos visto en ningún archivo anterior — parece un cruce de cobertura + plan comercial por PDV, no un rutero puro.
- Sí trae `Telefono`, nuevo campo que tampoco existía antes.
- Cada archivo también trae una hoja `Manual` con estructura parecida (sin `LATITUD`, con `PLAN`/`FECHA`) y una hoja `TD` vacía/auxiliar (igual que en los formatos anteriores).

**Cruce de universo confirmado:** `ID PDV` usa la misma numeración que `ID PUNTO VENTA` / `id_punto_sgi` ya cargado — de 1.834 `ID PDV` únicos en agosto (5 rutas, hojas SGI+Manual), **1.469 ya están en los 1.676 clientes cargados**, y **365 son nuevos**. Mismo llave, mismo universo, con más rotación.

**Implicación:** si se quiere incorporar agosto al pipeline, hace falta una tercera rama de lectura en el ETL (no reutiliza ni el parser SGI-legacy ni el ampliado), y las coordenadas para los PDV de agosto tendrían que resolverse por cruce contra el maestro existente (no vienen en el archivo). Esto es coherente con que agosto parece ser una fuente distinta (¿un export de "cobertura y plan comercial" en vez del rutero operativo día a día?) — vale la pena confirmar con el usuario/negocio el origen exacto de este archivo antes de construir el lector.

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
6. Extender `preparar_seed_centro.py` a junio-julio (mismo formato SGI legacy que ya entiende el ETL) — sin bloqueo de negocio pendiente, junio se carga con el hueco real de ESF-D-007 tal cual.
7. Agregar ESF-D-012 (papelero, Daniela Chaparro) al modelo de rutas — es una ruta más, se etiqueta "012" en la UI, sin tratamiento especial.
8. Decidir y luego construir el lector del formato ampliado (febrero-mayo, ~46% cobertura de coordenadas) y del formato nuevo de agosto (sin NIT, sin coordenadas, con `PLAN`/`VENTA` anual y categorías de producto) — quedan como los dos formatos aún sin decisión de incorporación (ver "Decisiones de negocio" arriba, puntos 4 y 5).
