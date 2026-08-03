import { X } from "lucide-react";
import { ruteroMensualEjemplo } from "../data/datosEjemplo";

const formatoCOP = (n: number) => `$${n.toLocaleString("es-CO")}`;

const nombresDia = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"];

export function DetalleRutaPanel({ esf, onCerrar }: { esf: string; onCerrar: () => void }) {
  const dias = ruteroMensualEjemplo[esf as keyof typeof ruteroMensualEjemplo] ?? [];

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalConVenta = dias.reduce((acc, d) => acc + d.puntosConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);

  return (
    <div className="w-[26rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-10">
      <div className="p-4 border-b border-gray-100 flex items-start justify-between">
        <div>
          <div className="flex items-center gap-2">
            <h3 className="brand-font font-bold text-lg">{esf}</h3>
            <span className="text-[10px] uppercase font-bold tracking-wider bg-gray-100 text-gray-500 px-1.5 py-0.5 rounded">
              ejemplo
            </span>
          </div>
          <p className="text-sm text-gray-500">Rutero de julio 2026, día a día</p>
        </div>
        <button onClick={onCerrar} className="text-gray-400 hover:text-gray-700 shrink-0">
          <X size={18} />
        </button>
      </div>

      <div className="grid grid-cols-3 gap-2 p-4 border-b border-gray-100">
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Programados</div>
          <div className="brand-font font-bold text-lg">{totalProgramados}</div>
        </div>
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Con venta</div>
          <div className="brand-font font-bold text-lg">{totalConVenta}</div>
        </div>
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Venta del mes</div>
          <div className="brand-font font-bold text-base">{formatoCOP(totalVenta)}</div>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto">
        <table className="w-full text-xs">
          <thead className="sticky top-0 bg-white border-b border-gray-100 text-gray-400">
            <tr>
              <th className="text-left font-semibold uppercase tracking-wider px-4 py-2">Día</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Progr.</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Con venta</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Venta total</th>
              <th className="text-right font-semibold uppercase tracking-wider px-4 py-2">Prom./punto</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-50">
            {dias.map((d) => {
              const fecha = new Date(d.fecha + "T00:00:00");
              const promedio = d.puntosConVenta > 0 ? d.ventaTotal / d.puntosConVenta : 0;
              return (
                <tr key={d.fecha} className="hover:bg-gray-50/80">
                  <td className="px-4 py-2 text-gray-700">
                    {nombresDia[fecha.getDay()]} {fecha.getDate()}
                  </td>
                  <td className="px-2 py-2 text-right text-gray-600">{d.puntosProgramados}</td>
                  <td className="px-2 py-2 text-right text-gray-600">{d.puntosConVenta}</td>
                  <td className="px-2 py-2 text-right text-gray-900 font-medium">{formatoCOP(d.ventaTotal)}</td>
                  <td className="px-4 py-2 text-right text-gray-600">{d.puntosConVenta > 0 ? formatoCOP(Math.round(promedio)) : "—"}</td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      <div className="p-3 border-t border-gray-100 text-[11px] text-gray-400 leading-relaxed">
        Cifras de ejemplo. La versión real cruza el rutero planificado con la venta identificada por ruta, cliente y
        fecha en sell-out.
      </div>
    </div>
  );
}
