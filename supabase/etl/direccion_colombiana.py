"""Convierte la nomenclatura de direcciones del maestro a algo que Google
entienda bien.

Por que hace falta: el 90% de las direcciones vienen SIN el '#' que separa la
via del cruce ("CL 129 53 12"). Mandadas asi, Google pega los numeros y
resuelve cualquier cosa -- en las pruebas devolvia Usaquen (norte) para
direcciones que decian SUR, un error de 15 km dentro de Bogota. Reconstruir
el '#' y el '-' arregla justamente eso.

Estructura real: <VIA> <numero_via>[letra] [SUR|ESTE] <cruce>[letra] <casa> [SUR|ESTE]
    CL 129 53 12          -> Calle 129 # 53-12
    CR 87C 26 SUR 68      -> Carrera 87C # 26 Sur-68
    CL 146 B 91 04        -> Calle 146B # 91-04     (letra suelta se pega al numero)
    CL 42 SUR 87 H 12     -> Calle 42 Sur # 87H-12
    CR 12D ESTE 58 38 SUR -> Carrera 12D Este # 58-38 Sur
"""

import re

VIAS = [
    (r"^(AK|AVENIDA CARRERA)\b", "Avenida Carrera"),
    (r"^(AC|AVENIDA CALLE)\b", "Avenida Calle"),
    (r"^(KR|CR|CRA|KRA|CARRERA|CRT)\b", "Carrera"),
    (r"^(CL|CLL|CLE|CALLE|CA)\b", "Calle"),
    (r"^(DG|DIAG|DIAGONAL)\b", "Diagonal"),
    (r"^(TV|TRANV|TRV|TRANSVERSAL)\b", "Transversal"),
    (r"^(AV|AUT|AUTOPISTA|AU)\b", "Avenida"),
    (r"^(VE|VDA|VRA|VEREDA)\b", "Vereda"),
]
# Detalle de interior: le estorba al geocodificador, que apunta a la fachada.
INTERIOR = re.compile(
    r"\s+(LC|LOCAL|PI|PISO|IN|INT|INTERIOR|APTO|APT|BG|BODEGA|OF|OFC|OFICINA|TO|TORRE|"
    r"ED|EDIFICIO|MZ|MANZANA|ET|ETAPA|CS|CASA|BR|BARRIO|SEC|SECTOR|UPPI)\b.*$"
)
CARDINAL = {"SUR": "Sur", "ESTE": "Este", "NORTE": "Norte", "OCCIDENTE": "Occidente", "BIS": "Bis"}


def _agrupar(tokens):
    """Pega las letras sueltas al numero anterior: ['146','B'] -> ['146B']."""
    salida = []
    for t in tokens:
        if (salida and re.fullmatch(r"[A-Z]{1,2}", t) and re.match(r"^\d", salida[-1])
                and t not in CARDINAL):
            salida[-1] += t
        else:
            salida.append(t)
    return salida


def normalizar(direccion: str) -> str | None:
    """Direccion lista para Google, o None si no se puede interpretar."""
    if not direccion:
        return None
    d = " ".join(direccion.split()).upper()
    d = INTERIOR.sub("", d)
    d = d.replace("#", " # ").replace("-", " - ").replace(".", " ")
    d = " ".join(d.split())

    via = None
    for patron, nombre in VIAS:
        if re.match(patron, d):
            via = nombre
            d = re.sub(patron, "", d, count=1).strip()
            break
    if via is None:
        return None
    if via == "Vereda":  # rural: no tiene numeracion, se manda tal cual
        return f"Vereda {d.title()}" if d else None

    tokens = _agrupar([t for t in d.split() if t not in ("#", "-")])
    grupos, cardinales = [], {}
    for t in tokens:
        if t in CARDINAL:
            # El cardinal pertenece al grupo que viene antes.
            if grupos:
                cardinales[len(grupos) - 1] = CARDINAL[t]
            continue
        if re.match(r"^\d", t):
            grupos.append(t)
        elif grupos and re.fullmatch(r"[A-Z]{1,2}", t):
            # Letra suelta = sufijo del numero anterior. Antes esto cortaba el
            # analisis y "CL 45 BIS B SUR # 13 N - 40" quedaba en "Calle 45
            # Bis", perdiendo el cruce y la casa (y con eso el SUR, que es
            # justo lo que manda el punto al otro lado de la ciudad).
            grupos[-1] += t
        elif grupos:
            break  # texto suelto de verdad: se ignora

    def con_cardinal(i):
        return grupos[i] + (f" {cardinales[i]}" if i in cardinales else "")

    if len(grupos) >= 3:
        return f"{via} {con_cardinal(0)} # {con_cardinal(1)}-{con_cardinal(2)}"
    if len(grupos) == 2:
        return f"{via} {con_cardinal(0)} # {con_cardinal(1)}"
    if len(grupos) == 1:
        return f"{via} {con_cardinal(0)}"
    return None
