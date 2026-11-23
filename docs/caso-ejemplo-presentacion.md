# Caso de ejemplo para presentaciones: ESF-D-011, jueves 21 de mayo de 2026

Búsqueda hecha el 2026-11-23 sobre la base de Supabase de esa fecha. Para repetirla con
datos nuevos:

```bash
app/api/venv/bin/python scripts/buscar_caso_ejemplo.py                       # may-sep 2026
app/api/venv/bin/python scripts/buscar_caso_ejemplo.py --desde 2026-07-01   # otro rango
```

El script solo lee. No imprime nombres de tiendas: muestra cada parada por su orden de
visita y su `cliente_id`.

## 1. El caso

Es el mejor día de ruta para mostrar el producto en una presentación. Tiene paradas
cercanas entre sí, buena venta y todos los datos completos. Reemplaza al caso del video
anterior (ESF-D-008, jueves 14 de mayo de 2026: 17 puntos, 7 con compra y $1,16 millones).

Para abrirlo en la página:

1. Ir a **Mapa de cobertura**.
2. Elegir **ESF-D-011** y **mayo de 2026**.
3. En el rutero día a día, hacer clic en **Jue 21**.

El mapa dibuja el recorrido del día y el panel muestra la productividad de las 16
paradas.

## 2. Cifras del día

| Indicador | Valor |
| --- | --- |
| Zona | Engativá Occidente (Bogotá), las 16 paradas |
| Paradas programadas | 16 |
| Recorrido | 6,2 km; unos 16 min en moto sin tráfico, en el orden del rutero |
| Distancia entre paradas | 232 m de mediana; el tramo más largo es de 1,4 km |
| Dispersión | Ninguna parada a más de 1,3 km del centro del recorrido |
| Paradas que compraron en mayo | 8 de 16, por $1.956.874 en total |
| Venta de la ruta ese día (panel) | 11 clientes con venta, $1.435.235 |
| Mismas 16 tiendas, meses anteriores | dic 2025 $643.509 · ene $623.324 · feb $1.072.412 · mar $1.127.580 · abr $530.291 |
| Frente a su meta de referencia | +145 % (la meta es el promedio de los 5 meses anteriores, $799.423) |
| Rango (Red maestra) | 16 de 16 con rango: 11 Distribuidor, 3 Recuperar, 2 Oro |
| Semáforo | 12 verde, 2 amarillo, 2 rojo |
| Visitas confirmadas en el SGI | 16 de 16, ese mismo día |
| Calidad del dato | Todas con coordenada, ningún orden reconstruido, los 15 tramos calculados por calle |

Mes completo de la ruta (ESF-D-011, mayo de 2026): 315 visitas programadas, 211
clientes con venta y $33.387.271 de venta real. Las cifras son de sell-out. En
ESF-D-011 no se suman pedidos gestionados, porque esa ruta sí tiene sell-out en mayo.

## 3. Las 16 paradas

Sin nombres: son personas naturales (Ley 1581).

| Orden | cliente_id | Compró en mayo | Última compra antes | Semáforo | Desde la anterior | Rango |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1277 | $166.691 | abr 2026 | verde | — | Distribuidor |
| 2 | 1278 | $106.521 | mar 2026 | verde | 718 m | Distribuidor |
| 3 | 1279 | $242.492 | mar 2026 | verde | 888 m | Distribuidor |
| 4 | 1280 | $482.783 | feb 2026 | verde | 495 m | Distribuidor |
| 5 | 1281 | $184.584 | abr 2026 | verde | 1.398 m | Distribuidor |
| 6 | 1282 | — | feb 2026 | verde | 24 m | Distribuidor |
| 7 | 1283 | $107.139 | mar 2026 | verde | 224 m | Distribuidor |
| 8 | 1284 | — | mar 2026 | verde | 334 m | Distribuidor |
| 9 | 1285 | — | nunca | rojo | 260 m | Distribuidor |
| 10 | 1286 | — | mar 2025 | rojo | 1.088 m | Recuperar |
| 11 | 1287 | $447.306 | ene 2026 | verde | 185 m | Distribuidor |
| 12 | 1288 | — | dic 2025 | amarillo | 20 m | Recuperar |
| 13 | 1289 | — | nov 2025 | amarillo | 128 m | Recuperar |
| 14 | 1290 | $219.359 | abr 2026 | verde | 32 m | Oro |
| 15 | 1291 | — | abr 2026 | verde | 232 m | Distribuidor |
| 16 | 1292 | — | mar 2026 | verde | 204 m | Oro |

El semáforo usa la misma regla que la página. Cuenta los meses calendario desde la
última compra: hasta 3 es verde, de 4 a 6 es amarillo, y más de 6 o nunca es rojo.

## 4. Qué contar con este caso

- **La ruta tiene sentido en el mapa.** Son 16 tiendas en un solo barrio y ningún tramo
  pasa de 1,4 km. El recorrido completo se hace en un cuarto de hora en moto.
- **El mejor mes del semestre.** Esas mismas tiendas compraron $1,96 millones en mayo, un
  145 % por encima de su promedio de los cinco meses anteriores.
- **El semáforo dice qué hacer mañana.** De las 16 tiendas, 12 están al día. Hay que
  insistir en 4: una nunca ha comprado, una no compra desde marzo de 2025 y dos no
  compran desde noviembre y diciembre de 2025.
- **Dos fuentes independientes coinciden.** Las 3 tiendas que la Red maestra clasifica como
  "Recuperar" son justo las que el semáforo pone en amarillo o en rojo por su historial
  de compra.
- **Lo planeado se hizo.** Las 16 visitas del rutero aparecen como hechas en el SGI ese
  mismo día. Es la prueba de que el plan, la visita y la venta se pueden cruzar tienda por
  tienda.

## 5. Cómo se eligió

**Universo:** se revisaron 666 días de ruta, de mayo a septiembre de 2026, en las rutas
con rutero y venta cargados (ESF-D-005, 006 y 007 a 011).

**Filtros obligatorios.** Un día se descarta si no cumple alguno:

| Filtro | Días descartados |
| --- | --- |
| Entre 14 y 30 paradas | 209 |
| Todas las paradas con coordenada | 31 |
| Ningún orden de visita reconstruido (`duplicado_sospechoso`) | 10 |
| Todos los tramos calculados en `tramos_distancia` | 46 |
| Todas las paradas a 3,5 km o menos del centro, y ningún tramo de más de 4 km | 324 |
| Al menos el 80 % de las paradas con rango | 33 |

Quedaron 13 candidatos. Sin el filtro de cercanía casi ningún día sirve para mostrar,
porque la mediana del tramo más largo de un día es de 10,9 km: las rutas suelen saltar de
una zona a otra.

**Puntaje, de 0 a 1**, para ordenar los candidatos:

- 40 %: paradas que compraron en el mes.
- 25 %: clientes con venta de la ruta ese día, frente al número de paradas.
- 20 %: qué tan compacto es el recorrido (km por parada).
- 15 %: venta de la ruta ese día, con tope en $2 millones.

**Lo que no se usó:** "compró el mismo día de la visita". El sell-out queda fechado
cuando factura el distribuidor, no cuando pasa el mercaimpulsador. Entre mayo y
septiembre, la mediana de tiendas que compran el mismo día de su visita es 0, y el
máximo es 4.

**Por qué mayo:** es el último mes con rutero completo y con las visitas reales del SGI
disponibles, porque el exporte llega hasta julio. Los mejores días de julio, agosto y
septiembre son más dispersos (16 a 28 km) o no se pueden confirmar contra el SGI.

## 6. Alternativas

| Ruta | Fecha | Paradas | Recorrido | Compraron en el mes | Venta de la ruta ese día | Visitas en SGI |
| --- | --- | --- | --- | --- | --- | --- |
| ESF-D-011 | mié 27 de mayo | 14 | 6,8 km | 5 de 14 ($2.694.998) | $1.413.071 | 14 de 14 |
| ESF-D-011 | mié 13 de mayo | 18 | 11,4 km | 7 de 18 ($1.440.604) | $2.554.395 | 18 de 18 |
| ESF-D-008 | mié 20 de mayo | 16 | 15,8 km | 7 de 16 ($1.815.718) | $2.455.503 | 16 de 16 |
| ESF-D-009 | mar 22 de septiembre | 15 | 20,0 km | 6 de 15 ($1.018.271) | $1.665.385 | sin dato (SGI hasta julio) |
| ESF-D-011 | jue 3 de septiembre | 17 | 16,7 km | 6 de 17 ($1.183.324) | $1.667.574 | sin dato (SGI hasta julio) |

ESF-D-011 repite las mismas 14 tiendas el 19 y el 27 de mayo. Es el ciclo semanal de la
ruta.

## 7. Antes de presentarlo

- **Nombres de las tiendas.** En este caso son personas naturales. En las diapositivas se
  tapan y se deja solo el número de orden. Las capturas no se suben al repositorio por la
  misma razón.
- **Rutas por calle.** La tabla `tramos_distancia` y la vista `v_ruta_tramos` ya están en
  la base desde el 2026-10-29. La tabla tiene 9.975 tramos al 2026-11-23, calculados con
  OSRM, perfil moto y sin tráfico. Las correcciones de coordenadas de noviembre borraron
  algunos, que quedan por recalcular; los de este caso están completos. El código que
  dibuja la línea por calle y muestra "a 720 m · 2 min de la anterior" todavía no está en
  `main` ni en el sitio en vivo. Mientras no se integre, el mapa en vivo une las paradas
  con línea recta.
- **"Clientes con venta" del panel.** El panel cuenta todas las ventas de la ruta con fecha
  de ese día, aunque la tienda no esté en el rutero del día. Por eso marca 11 clientes. El
  script cuenta 10, porque solo toma valores positivos y deja fuera una devolución.
