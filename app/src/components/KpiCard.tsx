export function KpiCard({
  etiqueta,
  valor,
  subtexto,
  tendencia,
}: {
  etiqueta: string;
  valor: string;
  subtexto: string;
  tendencia?: string;
}) {
  return (
    <div className="bg-gray-50 border border-gray-100 p-4 rounded-xl">
      <div className="text-gray-500 text-xs font-semibold mb-1 uppercase tracking-wider">{etiqueta}</div>
      <div className="brand-font text-2xl font-bold mb-1">{valor}</div>
      <div className="flex items-center justify-between text-xs">
        <span className="text-gray-500">{subtexto}</span>
        {tendencia && <span className="text-brand-green font-medium">{tendencia}</span>}
      </div>
    </div>
  );
}
