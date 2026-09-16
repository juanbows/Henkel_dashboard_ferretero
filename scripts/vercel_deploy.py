#!/usr/bin/env python3
"""Dispara un deploy de producción en Vercel para el commit actual de main.

Por qué existe: el proyecto de Vercel (`juanbows-projects/app`) tiene la
integración de GitHub conectada, pero el auto-deploy por push a `main` queda
atascado en `readyState: "BLOCKED"` (nunca llega a construir) por una causa
todavía no diagnosticada del todo -- se probó desactivar "Vercel
Authentication" (ssoProtection) y no lo arregló. Disparar el deploy a mano
por la API, en cambio, siempre funciona (~15-30s). Hasta que se resuelva la
causa raíz, correr esto después de cada `git push` a main.

Uso:
    python3 scripts/vercel_deploy.py

Requiere:
    - Sesión de Vercel CLI ya autenticada (`npx vercel login`, cuenta
      "juanbows" -- OJO, no cualquier cuenta: hay otra cuenta de Vercel en
      este mismo entorno con proyectos de un cliente distinto sin relación
      con este repo). Corré `npx vercel whoami` primero -- si dice algo
      distinto de "juanbows", hacé `npx vercel logout && npx vercel login`.
    - Este script lee el token OAuth que la CLI ya guardó en
      ~/.local/share/com.vercel.cli/auth.json (o el equivalente en tu SO) --
      no hace falta ni pedir ni pegar ningún token.

Qué NO hace: no construye nada localmente ni sube archivos -- le pide a
Vercel que construya desde el commit ya pusheado a GitHub (gitSource), así
que asegurate de haber hecho `git push` antes de correr esto.
"""

import json
import time
import urllib.error
import urllib.request

PROJECT_ID = "prj_HsjDzqQgVAa9gMhx9c0Sh2tAxDOS"  # juanbows-projects/app (recreado 2026-09-02)
TEAM_SLUG = "juanbows-projects"
GITHUB_ORG = "juanbows"
GITHUB_REPO = "Henkel_dashboard_ferretero"

AUTH_PATHS = [
    "~/.local/share/com.vercel.cli/auth.json",  # Linux
    "~/Library/Application Support/com.vercel.cli/auth.json",  # macOS
]


def _leer_token() -> str:
    import os

    for ruta in AUTH_PATHS:
        ruta_expandida = os.path.expanduser(ruta)
        if os.path.exists(ruta_expandida):
            with open(ruta_expandida) as f:
                return json.load(f)["token"]
    raise SystemExit(
        "No encontré el token de Vercel CLI. Corré `npx vercel login` primero "
        "(cuenta 'juanbows')."
    )


def _api(token: str, path: str, method: str = "GET", body: dict | None = None) -> dict:
    url = f"https://api.vercel.com{path}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Authorization", f"Bearer {token}")
    if data:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req) as resp:
            return json.load(resp)
    except urllib.error.HTTPError as e:
        print("Error de la API de Vercel:", e.code, e.read().decode())
        raise


def main() -> None:
    token = _leer_token()

    teams = _api(token, "/v2/teams")
    team = next((t for t in teams["teams"] if t.get("slug") == TEAM_SLUG), None)
    if not team:
        raise SystemExit(
            f"La cuenta autenticada no tiene el team '{TEAM_SLUG}'. "
            "¿Estás logueado con la cuenta de Vercel correcta? Corré `npx vercel whoami`."
        )

    print("Disparando deploy de producción desde main...")
    deploy = _api(
        token,
        f"/v13/deployments?teamId={team['id']}",
        method="POST",
        body={
            "name": "app",
            "project": PROJECT_ID,
            "target": "production",
            "gitSource": {
                "type": "github",
                "org": GITHUB_ORG,
                "repo": GITHUB_REPO,
                "ref": "main",
            },
        },
    )
    deployment_url = deploy["url"]
    print(f"  id: {deploy['id']}")
    print(f"  url: https://{deployment_url}")

    for _ in range(20):
        time.sleep(5)
        estado = _api(token, f"/v6/deployments/{deployment_url}")
        ready_state = estado.get("readyState")
        print(f"  estado: {ready_state}")
        if ready_state in ("READY", "ERROR", "CANCELED"):
            break
    else:
        print("  (se agotó el tiempo de espera del script, pero el deploy puede seguir en curso)")

    if ready_state == "READY":
        print("\nListo — https://app-inky-three-44.vercel.app/ ya sirve este commit.")
    elif ready_state == "BLOCKED":
        print(
            "\nQuedó BLOCKED (el mismo bug del auto-deploy por webhook). "
            "Si esto empieza a pasar también con este script, hay que investigar más a fondo."
        )
    else:
        print(f"\nTerminó en estado {ready_state} — revisar en el dashboard de Vercel.")


if __name__ == "__main__":
    main()
