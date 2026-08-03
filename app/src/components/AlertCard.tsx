import { AlertTriangle, AlertCircle } from "lucide-react";
import type { Severidad } from "../data/datosEjemplo";

const ETIQUETA_SEVERIDAD: Record<Severidad, string> = {
  alta: "alta",
  media: "media",
  baja: "baja",
};

export function AlertCard({
  severidad,
  titulo,
  descripcion,
  ruta,
  fecha,
}: {
  severidad: Severidad;
  titulo: string;
  descripcion: string;
  ruta: string;
  fecha: string;
}) {
  const esAlta = severidad === "alta";
  const esMedia = severidad === "media";

  const fondoIcono = esAlta ? "bg-brand-red/10" : esMedia ? "bg-brand-orange/10" : "bg-gray-100";
  const colorIcono = esAlta ? "text-brand-red" : esMedia ? "text-brand-orange" : "text-gray-500";
  const colorInsignia = esAlta ? "bg-brand-red text-white" : esMedia ? "bg-brand-orange text-white" : "bg-gray-200 text-gray-700";
  const colorBorde = esAlta ? "border-brand-red/20" : esMedia ? "border-brand-orange/20" : "border-gray-200";

  return (
    <div className={`bg-white rounded-2xl border ${colorBorde} p-6 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden`}>
      {esAlta && <div className="absolute top-0 left-0 w-1 h-full bg-brand-red" />}
      {esMedia && <div className="absolute top-0 left-0 w-1 h-full bg-brand-orange" />}

      <div className="flex items-start gap-4">
        <div className={`shrink-0 w-10 h-10 rounded-full ${fondoIcono} flex items-center justify-center`}>
          {esAlta ? <AlertTriangle className={colorIcono} size={20} /> : <AlertCircle className={colorIcono} size={20} />}
        </div>

        <div className="flex-1">
          <div className="flex items-center justify-between mb-2">
            <div className="flex items-center gap-2">
              <span className={`text-[10px] uppercase font-bold px-2 py-0.5 rounded tracking-wider ${colorInsignia}`}>
                {ETIQUETA_SEVERIDAD[severidad]}
              </span>
              <span className="text-xs font-semibold text-gray-400">{ruta}</span>
            </div>
            <span className="text-xs font-medium text-gray-400">{fecha}</span>
          </div>

          <h3 className="font-bold text-gray-900 mb-2 leading-tight">{titulo}</h3>
          <p className="text-sm text-gray-600 leading-relaxed mb-4">{descripcion}</p>

          <div className="flex gap-3">
            <button
              className={`text-sm font-semibold px-4 py-2 rounded-lg transition-colors ${
                esAlta
                  ? "bg-brand-red hover:bg-brand-red/90 text-white"
                  : esMedia
                    ? "bg-brand-orange hover:bg-brand-orange/90 text-white"
                    : "bg-gray-100 hover:bg-gray-200 text-gray-700"
              }`}
            >
              Revisar
            </button>
            <button className="text-sm font-semibold text-gray-500 hover:text-gray-800 px-4 py-2">Descartar</button>
          </div>
        </div>
      </div>
    </div>
  );
}
