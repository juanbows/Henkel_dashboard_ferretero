// Piezas visuales compartidas del rediseño (2026-11-10): esqueletos de carga
// con la forma del contenido final y un aviso de error pensado para quien usa
// el dashboard, no para quien lo programa.

import { RefreshCw, WifiOff } from "lucide-react";

export function Esqueleto({ className = "" }: { className?: string }) {
  return <span aria-hidden="true" className={`esqueleto ${className}`} />;
}

/** Filas de tabla en carga: anchos variados para que no parezca una rejilla. */
export function FilasEsqueleto({ filas = 6, columnas = 4 }: { filas?: number; columnas?: number }) {
  const anchos = ["w-3/5", "w-2/5", "w-1/2", "w-1/3", "w-2/3"];
  return (
    <div role="status" aria-label="Cargando" className="divide-y divide-gray-100">
      {Array.from({ length: filas }, (_, f) => (
        <div key={f} className="flex items-center gap-4 px-4 py-3">
          {Array.from({ length: columnas }, (_, c) => (
            <div key={c} className={c === 0 ? "flex-[2]" : "flex-1 flex justify-end"}>
              <Esqueleto className={`h-3 ${c === 0 ? anchos[f % anchos.length] : "w-16"}`} />
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}

export function AvisoError({ compacto = false, onReintentar }: { compacto?: boolean; onReintentar?: () => void }) {
  return (
    <div
      role="alert"
      className={`flex items-start gap-3 rounded-xl border border-negative/20 bg-negative-bg text-negative ${compacto ? "p-3" : "p-4"}`}
    >
      <WifiOff size={18} className="shrink-0 mt-0.5" />
      <div className="min-w-0">
        <p className="text-sm font-semibold">No pudimos cargar los datos</p>
        <p className="text-xs text-negative/80 mt-0.5">Revisa tu conexión e inténtalo de nuevo en unos segundos.</p>
        <button
          type="button"
          onClick={onReintentar ?? (() => window.location.reload())}
          className="mt-2 inline-flex items-center gap-1.5 rounded-md bg-white px-2.5 py-1 text-xs font-semibold text-negative ring-1 ring-negative/25 hover:bg-negative/5 transition-colors"
        >
          <RefreshCw size={12} />
          Reintentar
        </button>
      </div>
    </div>
  );
}
