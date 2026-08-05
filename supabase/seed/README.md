# Seed data — alcance CENTRO / 5 rutas activas de julio 2026

Generado por `supabase/etl/preparar_seed_centro.py`. **Esto NO se conecta a Supabase ni ejecuta ningún INSERT** — son CSV de staging con llaves naturales (`codigo_ruta`, `nit`, `id_punto_sgi`, `nombre` de vendedor, `cod_producto`, nombres de zona/marca/categoria) en vez de IDs numéricos, porque los IDs reales los asigna Postgres (`generated always as identity`) al cargar. El loader que inserte esto en Supabase debe resolver esas llaves naturales contra los IDs recién generados, en este orden de dependencia:

`regionales → canales → zonas → rutas → vendedores → clientes → asignaciones_ruta → rutas_puntos → marcas/categorias → subcategorias → productos → visitas → ventas`

## Filas por tabla

| Tabla | Filas | Fuente |
|---|---:|---|
| regionales | 1 | fijo ("CENTRO") |
| canales | 1 | fijo ("FERRETERO") |
| zonas | 30 | `Ruteros/CENTRO/*.xlsx` (columna ZONA por cliente) |
| rutas | 5 | fijo (ESF-D-007..011) |
| vendedores | 22 | SGI visitas + sell-out, ver limitación abajo |
| asignaciones_ruta | 13 | SGI visitas (rango de fechas observado) |
| clientes | 1.676 | `coordenadas/PDV ADHESIVOS.xlsx` + 26 coords manuales (100% del alcance), acotado a Ruteros/CENTRO |
| rutas_puntos | 2.052 | `Ruteros/CENTRO/*.xlsx` (planificación) |
| visitas | 30.699 | `sgi/*.csv`, acotado a PDV del rutero activo |
| marcas | 4 | `Ventas/sell out.xlsx` |
| categorias | 9 | `Ventas/sell out.xlsx` |
| subcategorias | 24 | `Ventas/sell out.xlsx` |
| productos | 77 | `Ventas/sell out.xlsx` |
| distribuidores / estados_pedido / estados_producto / causales_no_entrega | 0 | esos campos están 0% poblados en `sell out` para CENTRO — no es un descuido |
| ventas | 44.980 | `Ventas/sell out.xlsx`, deduplicado, unido a clientes por NIT |

`_rutas_puntos_resecuenciados.csv` es un archivo aparte (no es una tabla del esquema) que registra qué filas cambiaron de número de orden y por qué — ver punto 9 más abajo. `rutas_puntos.csv` ya no viola el `UNIQUE` del esquema (0 choques tras resecuenciar).

## Decisiones e inferencias que alguien de negocio debería confirmar

1. ~~Vendedores: dos sistemas sin llave común~~ **resuelto en su mayor parte (2026-07-31).** SGI (`ASESOR`/`SUPERVISOR`) y `sell out` (`ASM`/`MERCAIMPULSADOR`) no comparten un ID de empleado, solo nombres en texto libre. Cruce por nombre exacto: 4 de 13 coincidieron literal. Además se encontró un patrón sistemático: `sell out` trunca el nombre completo de SGI (le quita el primer nombre y/o el segundo apellido). Se verificaron 5 parejas candidatas por ese patrón y las 5 coinciden también en la misma ruta en ambos sistemas (evidencia independiente del nombre) — confirmadas por el usuario y fusionadas bajo el nombre completo de SGI (`NOMBRE_CANONICO` en el script). Total: 22 → 17 vendedores. Quedan 8 sin candidato (6 solo-SGI, 2 solo-sell-out) que se mantienen separados por no tener con qué emparejarlos: `JHON JAIRO GUTIERREZ RIAÑO`, `SERGIO ANDRES ARDILA HERRAN`, `BRANDON VÁSQUEZ SANCHEZ`, `FREDDY ALEXIS CEPEDA RINCON`, `ADRIANA JAZMIN DIAZ ANZOLA`, `JAIRO ANDRES LOPEZ CORTES`, `YEISSON EDUARDO SANCHEZ VELANDIA`, `DIDIER KARIN PAZ`.
2. ~~`SUPERVISOR` de SGI mapeado a `rol = 'ASM'`~~ **corregido (2026-07-31, revisión final).** Un primer intento asumió que Gerson reemplazó a Angela como ASM — el usuario aclaró que no: **Gerson es coordinador de toda la zona (un nivel arriba), Angela sigue siendo la ASM vigente de esa zona específica.** Jerarquía real: `MERCAIMPULSADOR → ASM (Angela) → COORDINADOR (Gerson)`. Esto requirió una migración nueva (`20260731190000_agrega_rol_coordinador.sql`) porque el CHECK original de `vendedores.rol` solo admitía `ASM`/`MERCAIMPULSADOR`, no `COORDINADOR`. Ya cargado y probado: Angela = `rol ASM, activo=true, supervisor=Gerson`; Gerson = `rol COORDINADOR, activo=true, sin supervisor`; los `MERCAIMPULSADOR` reportan a Angela, no a Gerson.
3. **`rutas.zona_id` se deja sin asignar.** Cada ruta cubre entre 5 y 9 zonas distintas (verificado), no una sola — el esquema modela `zona_id` como singular por ruta, lo cual no calza con los datos reales. La zona real vive en `clientes.zona_id`, que sí se pobló.
4. **`visitas.resultado` remapeado desde el catálogo real de SGI (14 valores) a los 4 del CHECK.** Es una inferencia de negocio (ver tabla `ESTADO_A_RESULTADO` en el script). El valor real de SGI se preserva en la columna extra `_estado_real_sgi` para no perder información — ningún valor real mapeó a `RECHAZADO`, el catálogo de SGI no distingue "el cliente rechazó la visita" de otras razones de no-visita.
5. **`ventas.fecha_pedido` aproximada al primer día del mes en 69% de los casos.** `FECHA REAL PEDIDO` solo está poblada en 30.9% de las filas de `sell out` en CENTRO; cuando falta, se usa el 1° del mes/año reportado. Columna extra `_fecha_aproximada_al_mes` marca cuáles.
6. ~~`ventas.cliente_id` solo resuelve el 71.5% de las filas~~ **retomado (2026-07-31).** 32.160 de 44.980 sí resuelven; las 12.820 restantes (1.821 NIT distintos, excluyendo el genérico `NIT 1`) se segmentaron por potencial (RFM simplificado) en `_ventas_clientes_potenciales.csv`: 507 ALTO, 1.021 MEDIO, 293 BAJO. Ver detalle y advertencias (concentración en ESF-D-007) en `docs/hallazgos-visitas-sgi.md`. Esto es informativo, no cambia la carga: esas 12.820 filas de `ventas` siguen yendo con `cliente_id = NULL`.
   - **Corrección aplicada (2026-07-31):** el posible duplicado de identidad detectado en el punto anterior sí era real — confirmado por el usuario. `NIT 80796756` (OMAR EDUARDO SEPULVEDA FLOREZ, aparecía en ESF-D-007) era un NIT mal digitado del mismo `NIT 807967566` (aparecía en ESF-D-010). Las 58 filas de `ventas` con el NIT viejo se consolidaron bajo `807967566` / `ESF-D-010` (`NIT_CORRECTIONS` en el script) — ya no hay ninguna fila con el NIT incorrecto.
7. **`ventas.producto_id` = `cod_producto`, con una sola descripción por código.** 56 de los 77 códigos de producto tenían más de una descripción distinta en la fuente (variantes de empaque/tier de precio); se tomó la más frecuente. Las demás variantes no se guardaron.
8. **`ventas.cantidad_vendida` negativa en 7.09% de las filas (3.187).** No es un error: son devoluciones/notas crédito (cantidad y valor negativos consistentes entre sí). El esquema no tiene CHECK de signo, así que cargan sin problema.
9. ~~Conflicto real de `UNIQUE` en `rutas_puntos`~~ **resuelto (2026-07-31).** Eran 15 combinaciones (ruta, fecha, orden) con 2 PDV en el mismo slot, más 1 fila 100% duplicada. Antes de tocar nada se verificó contra el historial real de visitas SGI para los 3 días anteriores al corte del export (2026-07-29): **en los 3, ambos PDV de cada choque sí fueron visitados ese día** — no es que uno esté mal, es que el archivo fuente numeró dos paradas reales con el mismo consecutivo. Se resecuenciaron los 4 días afectados completos (89 filas, no solo las que chocaban), ordenando por hora real de la visita ese día cuando existe, y por orden de aparición en el Excel original cuando no (el día `ESF-D-010 2026-07-30` es posterior al corte del export SGI, así que su orden final es por posición en el Excel, no verificado contra una visita real). Detalle de qué cambió en `_rutas_puntos_resecuenciados.csv`. La fila 100% duplicada (`ESF-D-011`, `2026-07-07`, orden 24, mismo PDV dos veces) se eliminó directamente. `rutas_puntos.csv` ya no viola el UNIQUE del esquema.
10. ~~2 PDV siguen sin coordenada~~ **resuelto (2026-07-31): 100% de coordenadas.** `2362902` (SONIA AREVALO) quedó en Medellín (lat 6.22, lon -75.56) pese a estar en la ruta ESF-D-009 (CENTRO/Bogotá) — confirmado explícitamente por el usuario como correcto, no es un error de geocodificación. Vale la pena que quien revise el mapa sepa que va a ver un punto fuera de Bogotá a propósito.
11. **NIT usado como llave de unión en vez de `ID PUNTO`** porque `sell out` trae `ID PUNTO = 0` en el 100% de las filas de CENTRO. El puente NIT↔`id_punto_sgi` (desde `Ruteros/CENTRO`) es limpio: 1.676↔1.676, 0 colisiones.
12. **`clientes.tiene_rut` y `ventas.extraruta`** se cargan en `false` por defecto — no hay dato fuente para ninguno de los dos en este alcance, no es una afirmación de que sea así.
13. **2 filas de `Ruteros/CENTRO` con fecha corrupta, descartadas.** El PDV `2175513` (ESF-D-010) trae un número crudo (`102624.588...`) en la celda de fecha en vez de una fecha real — no decodifica a ningún serial de Excel razonable (da un siglo sin sentido), así que se trata como dato corrupto y se descarta en vez de inventar una fecha. `rutas_puntos` bajó de 2.054 a 2.052 filas por esto.

## Ampliación a histórico febrero-julio 2026 + ESF-D-012 (2026-08-04)

Ver `docs/hallazgos-visitas-sgi.md` ("Ruteros ampliado — 6 meses") para el análisis completo previo a este cambio. Resumen de lo que cambió en el script y hallazgos nuevos encontrados **al ejecutar la carga real**, no solo al analizar:

14. **Dos formatos de origen (`SGI_LEGACY` y `AMPLIADO`) resueltos por archivo/hoja, no por mes fijo.** `clasificar_archivo_rutero()` decide por el nombre de archivo (`CHAPARRO`→papelero, `ULTIMO`→combinado con ruta por hoja, `ALEXIS GAONA`→008, patrón `ESF <numero>`→SGI legacy); `ruta_desde_nombre_hoja()` extrae la ruta de las hojas combinadas por los 3 dígitos finales del nombre. La hoja "FELIPE CASTAÑO ESPECIALISTA APL" no matchea ese patrón y se ignora automáticamente (además de estar excluida por instrucción explícita del usuario).
15. **Coordenada propia del archivo AMPLIADO, cuando es plausible, tiene prioridad sobre el maestro nacional.** Orden real usado: `MANUAL_COORDS` (excepciones a mano) → `LATITUD`/`LONGITUD` propia del Rutero si cae en rango físico → `coordenadas/PDV ADHESIVOS.xlsx`. Resultado real de la corrida: 27 manual, 786 propia del archivo, 1.204 del maestro nacional (1 con signo corregido) — **0 de 2.017 PDV sin coordenada.**
16. **Segundo ASM real descubierto: `CAMILO CORTÉS` (ESF-D-012), distinto de `ANGELA CASTRO`.** Confirmado en el 100% de las 310 filas de sell-out de ESF-D-012. La lógica anterior asumía un solo ASM en todo el alcance (`next(iter(asm_sellout))`) — ya no es cierto al sumar el papelero. Se corrigió para resolver el ASM real por mercaimpulsador (`merc_a_asm`, votación por fila) y se **dejó `supervisor_nombre` en blanco para Camilo** en vez de asumir que reporta a Gerson como Angela — no hay ninguna fuente (SGI no cubre ESF-D-012) que lo confirme. Pendiente de negocio, no de código.
17. **`LEIDY DAINIELA CHAPARRO CARABALLO` (typo, 193 filas) vs `LEIDY DANIELA CHAPARRO CARABALLO` (117 filas) en sell-out** son la misma persona — el nombre correcto es el que ella misma usa en sus Ruteros. Agregado a `NOMBRE_CANONICO`.
18. **El archivo de Ruteros del papelero no tiene columna `NIT` ni `CONSECUTIVO`** (su esquema de columnas es distinto incluso del resto del formato AMPLIADO — trae `ID REGISTRO`/`ID CLIENTE`/`CÉDULA JEFE`/`ID CANAL` en vez de esas dos). Efectos, ambos aceptados como reales en vez de fabricados:
    - **`orden_visita` para el papelero se deriva de la posición de aparición en el archivo**, agrupado por (ruta, fecha) — mismo criterio que ya se usaba para desempatar choques de consecutivo. Sin esto, las 3.871 filas del papelero se habrían descartado por "sin orden".
    - **Los 123 clientes de ESF-D-012 quedan con `nit = NULL`.** No hay ninguna fuente que cruce su `ID PUNTO VENTA` con un NIT (ni su propio Rutero, ni `coordenadas/PDV ADHESIVOS.xlsx`, que tampoco trae NIT). Sus 310 ventas de sell-out sí traen NIT real, pero no resuelven `cliente_id` por la misma razón — quedan igual que el resto de ventas sin cruce (`cliente_id NULL`), no es un caso especial nuevo.
19. **26 filas adicionales de fecha corrupta, todas en `RUTERO ABRIL DANIELA CHAPARRO.xlsx`** (mismo patrón que el hallazgo #13: número crudo en vez de fecha) — se descartan igual, sin inventar fecha. Total ahora 28 filas de fecha corrupta en todo el alcance ampliado (2 de antes + 26 nuevas).
20. **79 filas de `sell out.xlsx` con `FECHA REAL PEDIDO` como texto `DD/MM/AAAA`** (formato es-CO) en vez de fecha de Excel — las 79 son de ESF-D-012. El código original solo manejaba fecha-de-Excel o aproximaba al mes; se agregó un parseo explícito del patrón texto antes de caer al aproximado, para no perder precisión de fecha real que sí existe, solo mal tipada en el Excel fuente.

**Resultado final de la corrida (`python3 supabase/etl/preparar_seed_centro.py`):** `clientes` 1.676→**2.017** (+341, no +346: 5 PDV de la hoja "Felipe Castaño" ignorada no se solapaban con ninguna otra ruta), `rutas` 5→**6**, `vendedores` →**19** (+2: Camilo Cortés y Daniela Chaparro), `rutas_puntos` →**12.238** filas (feb-jul, hueco real de ESF-D-007 en junio preservado), `visitas` 30.699→**34.751** (el historial SGI de 1.5 años se extiende automáticamente a los PDV nuevos que ya tenían visitas previas), `ventas` →**45.248** (+ESF-D-012 real). Integridad referencial verificada: **0 filas huérfanas** en `rutas_puntos`/`visitas`/`ventas`/`asignaciones_ruta` contra `rutas`/`clientes`/`vendedores`.

## El loader — ya probado de punta a punta, y ahora idempotente

`supabase/etl/cargar_seed_centro.sql` + `cargar_seed_centro.sh` cargan estos CSV a las tablas reales, resolviendo cada llave natural contra el ID que Postgres genera (staging tables temporales + `insert ... select ... join`), y al final valida que el 100% de cada CSV quedó representado en su tabla.

**Se probó de verdad, no solo se escribió:** se montó un Postgres 16 local (sin Docker, sin sudo — binarios de `apt` directo) con un stub de PostGIS (no se pudo instalar la extensión real sin privilegios de root) y se corrió el loader completo contra las **tres migraciones** aplicadas en orden. Las 14 tablas cargaron el 100% de sus filas y la transacción cerró con `COMMIT`. Esto encontró y corrigió 3 bugs reales antes de que llegaran a tu Supabase:
- `\copy` no interpola variables de psql en el nombre de archivo en esta versión — se resolvió con el wrapper de shell que reemplaza la ruta antes de invocar `psql`.
- Un `RAISE EXCEPTION` con un `100%` literal en el mensaje rompía la validación final (Postgres interpreta `%` como placeholder) — se escapó como `100%%`.
- La resolución de `supervisor_id` solo buscaba entre vendedores `rol='ASM'` — se rompía para Angela (ASM) reportando a Gerson (rol='COORDINADOR'). Se quitó ese filtro de rol del `join`.

**Cambio de diseño (2026-08-04): dejó de abortar si la tabla ya tiene filas, ahora es idempotente.** El diseño original asumía una única carga inicial (abortaba si `clientes`/`ventas` no estaban vacías). Al ampliar el histórico a feb-jul + ESF-D-012 ya no sabíamos con certeza si el Supabase real seguía vacío o si ya tenía la carga de julio de una corrida anterior — en vez de asumir, cada `insert` ahora se salta las filas cuya llave natural ya existe en la tabla destino (`on conflict do nothing` donde hay un unique real; anti-join `where not exists` donde no lo hay — varias tablas de este esquema, como `clientes` y `vendedores`, no tienen unique en su llave natural). Probado de nuevo de punta a punta contra Postgres local: **corrida 1 sobre base vacía** → carga completa (2.017 clientes, 6 rutas, etc.), **corrida 2 inmediatamente después sobre la misma base sin truncar nada** → cero filas nuevas en las 14 tablas y la validación sigue pasando. Esto reveló un bug real de precisión: `ventas.valor_venta_general`/`cantidad_vendida` son `numeric(14,2)` y truncan al guardar, pero el texto crudo del CSV trae más decimales (artefacto de float de Excel/Python) — sin redondear el lado del CSV al comparar, el anti-join nunca reconocía una fila ya cargada y la habría duplicado en cualquier segunda corrida. Corregido con `round(..., 2)` en ambos lados de la comparación.

Antes de correr el loader contra tu Supabase real, aplica primero **las tres** migraciones (`supabase/migrations/*.sql`, en orden) si todavía no lo has hecho.

Uso contra tu Supabase real:

```
supabase/etl/cargar_seed_centro.sh "$DATABASE_URL"
```

`DATABASE_URL` debe ser la conexión con `service_role`/superusuario (las tablas tienen RLS activo sin policies todavía — con `anon` no vas a poder insertar nada). No la pegues en el chat ni la comitees; pasala como variable de entorno en el momento.

## Cómo volver a generar el seed (CSV)

```
python3 supabase/etl/preparar_seed_centro.py
```

Lee directamente de `coordenadas/`, `Ruteros/CENTRO/`, `sgi/`, `Ventas/sell out.xlsx` y sobrescribe todo `supabase/seed/*.csv`.
