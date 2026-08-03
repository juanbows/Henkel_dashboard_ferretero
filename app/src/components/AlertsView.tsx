import { ListFilter } from "lucide-react";
import { AlertCard } from "./AlertCard";
import { alertasEjemplo } from "../data/datosEjemplo";

export function AlertsView() {
  const altas = alertasEjemplo.filter((a) => a.severidad === "alta");
  const otras = alertasEjemplo.filter((a) => a.severidad !== "alta");

  return (
    <div className="flex-1 p-10 overflow-y-auto bg-surface">
      <div className="max-w-6xl mx-auto">
        <header className="mb-10 flex justify-between items-end">
          <div>
            <h1 className="brand-font text-4xl font-bold mb-2 tracking-tight">Centro de alertas</h1>
            <p className="text-gray-500 text-lg">Anomalías detectadas automáticamente que requieren atención.</p>
          </div>
          <div className="flex gap-2">
            <button className="flex items-center gap-2 bg-white border border-gray-200 px-4 py-2 rounded-lg font-medium text-sm text-gray-600 shadow-sm hover:bg-gray-50">
              <ListFilter size={16} /> Filtrar alertas
            </button>
          </div>
        </header>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
          <div className="md:col-span-2 space-y-6">
            <h3 className="font-bold text-gray-800 uppercase tracking-wider text-sm flex items-center gap-2">
              <div className="w-2 h-2 rounded-full bg-brand-red animate-pulse" />
              Atención crítica
            </h3>
            {altas.map((a) => (
              <AlertCard key={a.titulo} severidad={a.severidad} titulo={a.titulo} descripcion={a.descripcion} ruta={a.ruta} fecha={a.fecha} />
            ))}
          </div>

          <div className="space-y-6">
            <h3 className="font-bold text-gray-800 uppercase tracking-wider text-sm">Advertencias y observaciones</h3>
            {otras.map((a) => (
              <AlertCard key={a.titulo} severidad={a.severidad} titulo={a.titulo} descripcion={a.descripcion} ruta={a.ruta} fecha={a.fecha} />
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
