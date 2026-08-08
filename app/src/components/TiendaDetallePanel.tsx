import { useEffect, useState } from "react";
import { X, MapPin, Calendar, ShoppingCart, Package } from "lucide-react";
import { fetchClienteDetalle, type ClienteDetalle } from "../api";
import { GraficoVentaMensualCliente } from "./GraficoVentaMensualCliente";

const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;

const formatoFecha = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { day: "numeric", month: "long", year: "numeric" });

export function TiendaDetallePanel({ clienteId, onCerrar }: { clienteId: number; onCerrar: () => void }) {
  const [detalle, setDetalle] = useState<ClienteDetalle | null>(null);
  const [errorApi, setErrorApi] = useState<string | null>(null);

  useEffect(() => {
    setDetalle(null);
    setErrorApi(null);
    fetchClienteDetalle(clienteId)
      .then(setDetalle)
      .catch((err) => setErrorApi(err.message));
  }, [clienteId]);

  const maxValorProducto = Math.max(1, ...(detalle?.productosUltimaCompra.map((p) => p.valor ?? 0) ?? [1]));

  return (
    <div className="w-[30rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-20">
      <div className="p-3 border-b border-gray-100 flex items-start justify-between">
        <div className="min-w-0">
          <h3 className="brand-font font-bold text-base truncate">{detalle?.nombre ?? "Cargando…"}</h3>
          {detalle?.direccion && (
            <p className="text-xs text-gray-500 flex items-center gap-1 mt-0.5">
              <MapPin size={11} className="shrink-0" />
              {detalle.direccion}
              {detalle.zona ? ` · ${detalle.zona}` : ""}
            </p>
          )}
        </div>
        <button onClick={onCerrar} className="text-gray-400 hover:text-gray-700 shrink-0 ml-2">
          <X size={18} />
        </button>
      </div>

      {errorApi && (
        <div className="bg-brand-red/5 border-b border-brand-red/20 p-2.5 text-xs text-brand-red">
          No se pudo cargar el detalle ({errorApi}).
        </div>
      )}

      {!detalle && !errorApi && <div className="p-4 text-sm text-gray-400 text-center">Cargando…</div>}

      {detalle && (
        <div className="flex-1 min-h-0 overflow-y-auto p-3 flex flex-col gap-4">
          <div className="grid grid-cols-2 gap-2">
            <div className="bg-gray-50 rounded-lg p-2.5">
              <div className="text-[10px] uppercase text-gray-400 font-semibold flex items-center gap-1">
                <Calendar size={11} /> Última visita
              </div>
              <div className="text-sm font-semibold text-gray-800 mt-0.5">
                {detalle.ultima_visita ? formatoFecha(detalle.ultima_visita) : "Sin visita registrada"}
              </div>
            </div>
            <div className="bg-gray-50 rounded-lg p-2.5">
              <div className="text-[10px] uppercase text-gray-400 font-semibold flex items-center gap-1">
                <ShoppingCart size={11} /> Última compra
              </div>
              <div className="text-sm font-semibold text-gray-800 mt-0.5">
                {detalle.ultima_compra ? formatoFecha(detalle.ultima_compra) : "Sin compra atribuible a esta tienda"}
              </div>
              {detalle.ultima_compra && (
                <div className="text-xs text-brand-aqua font-medium mt-0.5">
                  {detalle.monto_ultima_compra != null ? formatoCOP(detalle.monto_ultima_compra) : "Monto no disponible"}
                </div>
              )}
            </div>
          </div>

          {!detalle.ultima_compra && (
            <p className="text-[11px] text-gray-400 leading-relaxed -mt-2">
              El cruce de ventas por NIT no resuelve el 100% de las filas (~79% real, ver docs) — esta tienda puede
              tener compras reales que no se le atribuyeron.
            </p>
          )}

          <div>
            <div className="text-[11px] font-semibold uppercase tracking-wider text-gray-400 mb-2">
              Venta mensual real
            </div>
            <div className="bg-gray-50/60 rounded-lg border border-gray-100 p-2">
              <GraficoVentaMensualCliente serie={detalle.serieMensual} />
            </div>
          </div>

          <div>
            <div className="text-[11px] font-semibold uppercase tracking-wider text-gray-400 mb-2 flex items-center gap-1.5">
              <Package size={12} />
              Productos de la última compra{detalle.ultima_compra ? ` (${formatoFecha(detalle.ultima_compra)})` : ""}
            </div>
            {detalle.productosUltimaCompra.length === 0 && (
              <div className="text-xs text-gray-400 px-1">Sin productos atribuibles a esta tienda.</div>
            )}
            <div className="flex flex-col gap-2">
              {detalle.productosUltimaCompra.map((p, i) => (
                <div key={`${p.producto}-${i}`}>
                  <div className="flex justify-between items-baseline text-xs mb-1">
                    <span className="text-gray-700 font-medium truncate pr-2">
                      {p.producto} {p.marca && <span className="text-gray-400">· {p.marca}</span>}
                    </span>
                    <span className="text-gray-900 font-semibold shrink-0">
                      {p.valor != null ? formatoCOP(p.valor) : "N/D"}
                    </span>
                  </div>
                  <div className="h-1.5 bg-gray-100 rounded-full overflow-hidden">
                    <div
                      className="h-full bg-brand-aqua rounded-full"
                      style={{ width: `${Math.max(4, ((p.valor ?? 0) / maxValorProducto) * 100)}%` }}
                    />
                  </div>
                  <div className="text-[10px] text-gray-400 mt-0.5">{p.cantidad} unidades</div>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
