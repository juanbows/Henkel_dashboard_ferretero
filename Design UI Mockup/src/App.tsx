import React, { useState } from 'react';
import { MapPin, AlertTriangle, TrendingUp, Search, Calendar, ChevronDown, ListFilter, AlertCircle, RefreshCw } from 'lucide-react';

const ROUTES = ['ESF-D-007', 'ESF-D-008', 'ESF-D-009', 'ESF-D-010', 'ESF-D-011'];

export default function App() {
  const [activeTab, setActiveTab] = useState<'coverage' | 'sales' | 'alerts'>('coverage');
  const [selectedRoute, setSelectedRoute] = useState<string>('All Routes');

  return (
    <div className="flex h-screen bg-surface font-base overflow-hidden flex-col">
      {/* Top Navbar */}
      <header className="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-6 shrink-0 z-20 shadow-sm">
        <div className="flex items-center gap-6">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 bg-brand-red rounded flex items-center justify-center text-white font-bold brand-font">H</div>
            <span className="brand-font font-bold text-lg text-text-body">Henkel</span>
            <span className="text-gray-400 mx-2">|</span>
            <span className="font-semibold text-gray-700">CENTRO Commercial</span>
          </div>
          <nav className="flex gap-1 ml-4">
            <TabButton active={activeTab === 'coverage'} onClick={() => setActiveTab('coverage')}>Coverage Map</TabButton>
            <TabButton active={activeTab === 'sales'} onClick={() => setActiveTab('sales')}>Route Sales</TabButton>
            <TabButton active={activeTab === 'alerts'} onClick={() => setActiveTab('alerts')}>
              Alerts
              <span className="ml-2 bg-brand-red text-white text-xs px-1.5 py-0.5 rounded-full font-bold">12</span>
            </TabButton>
          </nav>
        </div>
        <div className="flex items-center gap-4">
          <div className="flex items-center gap-2 border border-gray-200 rounded-md px-3 py-1.5 bg-gray-50 text-sm">
            <Calendar size={16} className="text-gray-500" />
            <span>Jul 2026</span>
          </div>
          <div className="h-8 w-8 bg-brand-warm-grey rounded-full flex items-center justify-center font-bold text-gray-700">
            A
          </div>
        </div>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 relative flex">
        {activeTab === 'coverage' && <CoverageView />}
        {activeTab === 'sales' && <SalesView />}
        {activeTab === 'alerts' && <AlertsView />}
      </main>
    </div>
  );
}

function TabButton({ active, onClick, children }: { active: boolean, onClick: () => void, children: React.ReactNode }) {
  return (
    <button 
      onClick={onClick}
      className={`px-4 py-2 rounded-md text-sm font-medium transition-colors ${
        active ? 'bg-gray-100 text-brand-red' : 'text-gray-600 hover:bg-gray-50'
      }`}
    >
      {children}
    </button>
  );
}

function CoverageView() {
  return (
    <div className="flex-1 flex relative">
      {/* Sidebar Overlay */}
      <div className="w-96 bg-white/90 backdrop-blur-md border-r border-gray-200 p-6 flex flex-col gap-6 z-10 shadow-lg shrink-0 overflow-y-auto">
        <div>
          <h2 className="brand-font text-2xl font-bold mb-1 text-text-body">Bogotá Coverage</h2>
          <p className="text-sm text-gray-500">1,676 total POS • 5 Active Routes</p>
        </div>

        {/* Global Filters */}
        <div className="flex flex-col gap-3">
          <div className="flex gap-2">
            <select className="flex-1 border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua">
              <option>All Routes (5)</option>
              {ROUTES.map(r => <option key={r}>{r}</option>)}
            </select>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-2 gap-4">
          <KpiCard label="Visited (Jul)" value="1,204" subtext="71.8% of base" trend="+2.1%" />
          <KpiCard label="Pending" value="470" subtext="28.2% of base" color="brand-orange" />
        </div>

        {/* Missing Coords Alert */}
        <div className="bg-gray-50 border border-gray-200 rounded-lg p-4 flex items-start gap-3">
          <AlertCircle className="text-brand-aqua shrink-0 mt-0.5" size={18} />
          <div>
            <h4 className="font-semibold text-sm">2 POS pending geocoding</h4>
            <p className="text-xs text-gray-500 mt-1">Coordinates not yet located. Not visible on map.</p>
          </div>
        </div>

        {/* Rep Ranking */}
        <div>
          <h3 className="font-bold mb-3 brand-font">Route Compliance</h3>
          <div className="flex flex-col gap-2">
            {[
              { id: 'ESF-D-010', percent: 92, val: '310 / 337' },
              { id: 'ESF-D-007', percent: 85, val: '290 / 341' },
              { id: 'ESF-D-009', percent: 76, val: '254 / 334' },
              { id: 'ESF-D-011', percent: 61, val: '201 / 329' },
              { id: 'ESF-D-008', percent: 44, val: '149 / 335' },
            ].map(r => (
              <div key={r.id} className="flex items-center gap-3 text-sm">
                <span className="w-20 font-medium text-gray-700">{r.id}</span>
                <div className="flex-1 h-2 bg-gray-100 rounded-full overflow-hidden">
                  <div 
                    className={`h-full ${r.percent > 80 ? 'bg-brand-green' : r.percent > 60 ? 'bg-brand-orange' : 'bg-brand-red'}`} 
                    style={{width: `${r.percent}%`}}
                  />
                </div>
                <span className="text-xs text-gray-500 w-16 text-right">{r.val}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Map Area */}
      <div className="flex-1 relative bg-brand-warm-grey">
        {/* Placeholder Map Visual */}
        <div className="absolute inset-0 opacity-40 bg-[url('https://images.unsplash.com/photo-1524661135-423995f22d0b?w=1600&h=1200&fit=crop&auto=format')] bg-cover bg-center mix-blend-multiply" />
        
        {/* Map Dots Mockup */}
        <div className="absolute inset-0">
           {/* Clusters & Points */}
           <div className="absolute top-1/4 left-1/3 w-16 h-16 rounded-full bg-brand-green/20 flex items-center justify-center border border-brand-green/40">
             <div className="w-8 h-8 rounded-full bg-brand-green flex items-center justify-center text-white font-bold text-xs">412</div>
           </div>
           <div className="absolute top-1/2 left-1/2 w-12 h-12 rounded-full bg-brand-orange/20 flex items-center justify-center border border-brand-orange/40">
             <div className="w-6 h-6 rounded-full bg-brand-orange flex items-center justify-center text-white font-bold text-xs">85</div>
           </div>
           <div className="absolute top-[40%] left-[60%] w-3 h-3 rounded-full bg-brand-red border border-white shadow-sm" />
           <div className="absolute top-[42%] left-[58%] w-3 h-3 rounded-full bg-brand-red border border-white shadow-sm" />
        </div>

        {/* Time Scrubber */}
        <div className="absolute bottom-8 left-1/2 -translate-x-1/2 bg-white/90 backdrop-blur rounded-full px-6 py-3 shadow-lg border border-gray-200 flex items-center gap-4">
           <button className="text-gray-500 hover:text-brand-red"><RefreshCw size={18} /></button>
           <div className="w-64 h-1 bg-gray-200 rounded-full relative">
             <div className="absolute left-0 top-0 h-full w-3/4 bg-brand-aqua rounded-full" />
             <div className="absolute left-3/4 top-1/2 -translate-y-1/2 w-3 h-3 bg-white border-2 border-brand-aqua rounded-full shadow" />
           </div>
           <span className="text-xs font-semibold text-gray-600 w-16">Jul 18, 2026</span>
        </div>
      </div>
    </div>
  );
}

function SalesView() {
  return (
    <div className="flex-1 p-10 overflow-y-auto bg-surface">
      <div className="max-w-6xl mx-auto space-y-10">
        <header className="flex justify-between items-end border-b border-gray-200 pb-6">
          <div>
            <h1 className="brand-font text-4xl font-bold mb-2 tracking-tight">Route Sales Performance</h1>
            <p className="text-gray-500 text-lg">Aggregated managed sales across the 5 active CENTRO routes.</p>
          </div>
          <div className="flex items-center gap-3">
            <span className="text-sm font-medium text-gray-400 uppercase tracking-wider">Currency</span>
            <div className="bg-white border border-gray-200 rounded-md px-3 py-1 font-semibold text-gray-700 shadow-sm">COP (Millions)</div>
          </div>
        </header>

        <div className="grid grid-cols-12 gap-8">
          <div className="col-span-12 lg:col-span-8 space-y-6">
            <div className="bg-white p-8 rounded-2xl border border-gray-200 shadow-sm relative overflow-hidden group">
              <div className="absolute top-0 right-0 w-64 h-64 bg-brand-aqua/5 rounded-full blur-3xl -mr-10 -mt-10 transition-transform group-hover:scale-110" />
              
              <div className="flex justify-between items-start mb-8 relative z-10">
                <div>
                  <h3 className="font-semibold text-gray-500 uppercase tracking-wider mb-2">Managed Sales (MTD)</h3>
                  <div className="flex items-baseline gap-3">
                    <div className="brand-font text-5xl font-bold text-gray-900">$412.5</div>
                    <div className="text-brand-green font-medium flex items-center bg-brand-green/10 px-2 py-1 rounded-md text-sm">
                      <TrendingUp size={14} className="mr-1" />
                      +8.4%
                    </div>
                  </div>
                </div>
                <div className="bg-gray-50 px-3 py-1.5 rounded-md text-xs font-semibold text-gray-500 border border-gray-100">
                  Jul 1 - Jul 18, 2026
                </div>
              </div>
              
              <div className="h-56 flex items-end gap-3 mt-4 relative z-10">
                {[30, 45, 25, 60, 50, 80, 40, 55, 70, 90, 85, 100].map((h, i) => (
                  <div key={i} className="flex-1 flex flex-col justify-end group/bar">
                    <div 
                      className="w-full bg-brand-sage rounded-t-sm transition-all duration-300 group-hover/bar:bg-brand-aqua opacity-80 group-hover/bar:opacity-100" 
                      style={{height: `${h}%`}} 
                    />
                  </div>
                ))}
              </div>
            </div>

            <div className="bg-white border border-gray-200 rounded-2xl overflow-hidden shadow-sm">
              <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
                <h3 className="font-bold text-lg brand-font text-gray-800">Route Breakdown</h3>
                <button className="text-sm text-brand-aqua font-semibold flex items-center hover:underline">
                  Export Data <ChevronDown size={14} className="ml-1" />
                </button>
              </div>
              <table className="w-full text-left text-sm">
                <thead className="bg-white text-gray-400 border-b border-gray-100">
                  <tr>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Route</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Active POS</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Sales (M)</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">vs Quota</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Performance</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {ROUTES.map((r, i) => {
                    const sales = 80 - i * 12;
                    return (
                      <tr key={r} className="hover:bg-gray-50/80 transition-colors group">
                        <td className="px-6 py-4 font-bold text-gray-800">{r}</td>
                        <td className="px-6 py-4 text-gray-600">3{i}2</td>
                        <td className="px-6 py-4 font-semibold text-gray-900">${sales}</td>
                        <td className="px-6 py-4">
                          <span className="bg-gray-100 text-gray-400 text-xs px-2 py-1 rounded font-medium italic">N/A</span>
                        </td>
                        <td className="px-6 py-4">
                          <div className="w-24 h-1.5 bg-gray-100 rounded-full overflow-hidden">
                            <div className="h-full bg-brand-aqua opacity-60 group-hover:opacity-100 transition-opacity" style={{width: `${(sales / 80) * 100}%`}} />
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
          
          <div className="col-span-12 lg:col-span-4 space-y-6">
            <div className="bg-gray-50 p-8 rounded-2xl border-2 border-dashed border-gray-200 flex flex-col justify-center items-center text-center h-72">
               <div className="w-16 h-16 bg-white shadow-sm border border-gray-100 rounded-full flex items-center justify-center text-gray-300 mb-6">
                 <TrendingUp size={24} className="opacity-50" />
               </div>
               <h3 className="brand-font text-2xl font-bold mb-3 text-gray-800">Monthly Quota</h3>
               <p className="text-gray-500 mb-6 px-2 leading-relaxed">No quota target has been defined in the current dataset for these routes.</p>
               <div className="inline-flex items-center gap-2 bg-white border border-gray-200 text-gray-600 px-4 py-2 rounded-full text-sm font-semibold shadow-sm">
                 <AlertCircle size={14} className="text-gray-400" />
                 Data Not Available
               </div>
            </div>

            <div className="bg-brand-warm-grey/30 p-6 rounded-2xl border border-brand-warm-grey/50">
              <h4 className="font-bold text-gray-800 mb-2 flex items-center gap-2">
                <MapPin size={16} className="text-brand-aqua" /> POS Granularity
              </h4>
              <p className="text-sm text-gray-600 leading-relaxed">
                Sales are currently aggregated at the route level. Per-POS sales breakdown is disabled due to missing POS ID associations in the sell-out feed.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function AlertsView() {
  return (
    <div className="flex-1 p-10 overflow-y-auto bg-surface">
      <div className="max-w-6xl mx-auto">
        <header className="mb-10 flex justify-between items-end">
          <div>
            <h1 className="brand-font text-4xl font-bold mb-2 tracking-tight">Action Center</h1>
            <p className="text-gray-500 text-lg">Auto-detected anomalies requiring managerial intervention.</p>
          </div>
          <div className="flex gap-2">
            <button className="flex items-center gap-2 bg-white border border-gray-200 px-4 py-2 rounded-lg font-medium text-sm text-gray-600 shadow-sm hover:bg-gray-50">
              <ListFilter size={16} /> Filter Alerts
            </button>
          </div>
        </header>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
          <div className="md:col-span-2 space-y-6">
            <h3 className="font-bold text-gray-800 uppercase tracking-wider text-sm flex items-center gap-2">
              <div className="w-2 h-2 rounded-full bg-brand-red animate-pulse" />
              Critical Attention Required
            </h3>
            
            <AlertCard 
              severity="high" 
              title="Route ESF-D-008 has not been visited in over 15 days"
              description="Compliance has plummeted to 44%. 186 individual points of sale are currently pending their scheduled visit. This severely impacts regional coverage metrics."
              route="ESF-D-008"
              date="2 hours ago"
            />
            
            <AlertCard 
              severity="high" 
              title="Outlier Detected: Zero sales registered"
              description="Route ESF-D-009 shows active GPS visits but absolutely no managed sales have been recorded for 3 consecutive days. Possible sync failure or field issue."
              route="ESF-D-009"
              date="5 hours ago"
            />
          </div>

          <div className="space-y-6">
             <h3 className="font-bold text-gray-800 uppercase tracking-wider text-sm">
              Warnings & Observations
            </h3>

            <AlertCard 
              severity="medium" 
              title="Possible duplicate POS near Suba"
              description="Two hardware stores within 10 meters with nearly identical names."
              route="ESF-D-011"
              date="1 day ago"
            />
            
            <AlertCard 
              severity="low" 
              title="Coverage Target Reached"
              description="Route ESF-D-010 is performing exceptionally, hitting 92% coverage."
              route="ESF-D-010"
              date="2 days ago"
            />
          </div>
        </div>
      </div>
    </div>
  );
}

function KpiCard({ label, value, subtext, trend, color = 'brand-aqua' }: any) {
  return (
    <div className="bg-gray-50 border border-gray-100 p-4 rounded-xl">
      <div className="text-gray-500 text-xs font-semibold mb-1 uppercase tracking-wider">{label}</div>
      <div className="brand-font text-2xl font-bold mb-1">{value}</div>
      <div className="flex items-center justify-between text-xs">
        <span className="text-gray-500">{subtext}</span>
        {trend && <span className={`text-${color} font-medium`}>{trend}</span>}
      </div>
    </div>
  );
}

function AlertCard({ severity, title, description, route, date }: any) {
  const isHigh = severity === 'high';
  const isMedium = severity === 'medium';
  
  const iconBg = isHigh ? 'bg-brand-red/10' : isMedium ? 'bg-brand-orange/10' : 'bg-gray-100';
  const iconColor = isHigh ? 'text-brand-red' : isMedium ? 'text-brand-orange' : 'text-gray-500';
  const badgeColor = isHigh ? 'bg-brand-red text-white' : isMedium ? 'bg-brand-orange text-white' : 'bg-gray-200 text-gray-700';
  const borderColor = isHigh ? 'border-brand-red/20' : isMedium ? 'border-brand-orange/20' : 'border-gray-200';

  return (
    <div className={`bg-white rounded-2xl border ${borderColor} p-6 shadow-sm hover:shadow-md transition-shadow relative overflow-hidden group`}>
      {isHigh && <div className="absolute top-0 left-0 w-1 h-full bg-brand-red" />}
      {isMedium && <div className="absolute top-0 left-0 w-1 h-full bg-brand-orange" />}
      
      <div className="flex items-start gap-4">
        <div className={`shrink-0 w-10 h-10 rounded-full ${iconBg} flex items-center justify-center`}>
          {isHigh ? <AlertTriangle className={iconColor} size={20} /> : <AlertCircle className={iconColor} size={20} />}
        </div>
        
        <div className="flex-1">
          <div className="flex items-center justify-between mb-2">
            <div className="flex items-center gap-2">
              <span className={`text-[10px] uppercase font-bold px-2 py-0.5 rounded tracking-wider ${badgeColor}`}>
                {severity}
              </span>
              <span className="text-xs font-semibold text-gray-400">{route}</span>
            </div>
            {date && <span className="text-xs font-medium text-gray-400">{date}</span>}
          </div>
          
          <h3 className="font-bold text-gray-900 mb-2 leading-tight">{title}</h3>
          <p className="text-sm text-gray-600 leading-relaxed mb-4">{description}</p>
          
          <div className="flex gap-3">
            <button className={`text-sm font-semibold px-4 py-2 rounded-lg transition-colors ${
              isHigh ? 'bg-brand-red hover:bg-brand-red/90 text-white' : 
              isMedium ? 'bg-brand-orange hover:bg-brand-orange/90 text-white' : 
              'bg-gray-100 hover:bg-gray-200 text-gray-700'
            }`}>
              Review Issue
            </button>
            <button className="text-sm font-semibold text-gray-500 hover:text-gray-800 px-4 py-2">
              Dismiss
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
