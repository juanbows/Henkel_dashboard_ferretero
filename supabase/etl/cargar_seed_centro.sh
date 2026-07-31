#!/usr/bin/env bash
# Carga supabase/seed/*.csv en las tablas reales via cargar_seed_centro.sql.
#
# Uso:
#   supabase/etl/cargar_seed_centro.sh "$DATABASE_URL" [ruta/a/supabase/seed]
#
# DATABASE_URL: cadena de conexion de Postgres (postgresql://user:pass@host:port/db).
#   No la pegues en texto plano en ningun lado que se comitee -- pasala como
#   variable de entorno o argumento en el momento.
# El segundo argumento es opcional; por defecto usa supabase/seed/ relativo
# a este script.
set -euo pipefail

DATABASE_URL="${1:?Uso: cargar_seed_centro.sh <DATABASE_URL> [ruta/a/supabase/seed]}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEED_DIR="${2:-$SCRIPT_DIR/../seed}"
SEED_DIR="$(cd "$SEED_DIR" && pwd)"

for f in regionales canales zonas rutas vendedores asignaciones_ruta clientes rutas_puntos visitas marcas categorias subcategorias productos ventas; do
  if [ ! -f "$SEED_DIR/$f.csv" ]; then
    echo "Falta $SEED_DIR/$f.csv -- corre primero: python3 supabase/etl/preparar_seed_centro.py" >&2
    exit 1
  fi
done

sed "s|__SEED_DIR__|$SEED_DIR|g" "$SCRIPT_DIR/cargar_seed_centro.sql" | psql "$DATABASE_URL" -v ON_ERROR_STOP=1
