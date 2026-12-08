import { useEffect, useState } from 'react';
import { Activity, AlertTriangle, CheckCircle2, ChevronLeft, ChevronRight, Database, LayoutDashboard, LogOut, Menu, RefreshCw, Shield, Users, WifiOff } from 'lucide-react';
import { AdminApiError, getOverview, type Overview } from './api';

const navigation = [
  ['Dashboard', LayoutDashboard], ['Users', Users], ['Devices', Shield], ['Datasets', Database], ['Sync operations', Activity],
] as const;

export function App() {
  const [collapsed, setCollapsed] = useState(localStorage.getItem('kipi_admin_sidebar') === 'collapsed');
  const [dark, setDark] = useState(localStorage.getItem('kipi_admin_theme') === 'dark');
  const [overview, setOverview] = useState<Overview>();
  const [error, setError] = useState<string>();
  const [loading, setLoading] = useState(true);

  const load = async () => {
    setLoading(true); setError(undefined);
    try { setOverview(await getOverview()); } catch (cause) { setError(cause instanceof AdminApiError ? cause.message : 'Unable to reach the administrator API.'); } finally { setLoading(false); }
  };
  useEffect(() => { void load(); }, []);
  useEffect(() => { document.documentElement.dataset.theme = dark ? 'dark' : 'light'; localStorage.setItem('kipi_admin_theme', dark ? 'dark' : 'light'); }, [dark]);
  useEffect(() => { localStorage.setItem('kipi_admin_sidebar', collapsed ? 'collapsed' : 'expanded'); }, [collapsed]);

  return <div className="app-shell">
    <aside className={collapsed ? 'sidebar collapsed' : 'sidebar'}>
      <div className="brand"><span className="brand-mark">K</span>{!collapsed && <span>Kipi Money</span>}</div>
      <nav aria-label="Administration navigation">{navigation.map(([label, Icon]) => <button className={label === 'Dashboard' ? 'nav-item active' : 'nav-item'} key={label} title={label}><Icon size={18} /><span>{!collapsed && label}</span></button>)}</nav>
      <button className="collapse" onClick={() => setCollapsed(!collapsed)} aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}>{collapsed ? <ChevronRight size={18} /> : <ChevronLeft size={18} />}</button>
    </aside>
    <main className="main"><header className="header"><div className="mobile-title"><Menu size={20} /> Administration</div><div className="header-actions"><button className="icon-button" onClick={() => setDark(!dark)} aria-label="Toggle theme">{dark ? '☀' : '◐'}</button><button className="profile"><span className="avatar">A</span><span>Administrator</span></button><button className="icon-button" aria-label="Sign out"><LogOut size={17} /></button></div></header>
      <section className="content"><div className="page-heading"><div><p className="eyebrow">Workspace</p><h1>Platform dashboard</h1><p className="muted">Operational telemetry from the authenticated admin API.</p></div><button className="button secondary" onClick={() => void load()} disabled={loading}><RefreshCw size={16} className={loading ? 'spin' : ''} /> Refresh</button></div>
        {error ? <div className="notice warning"><WifiOff size={19} /><div><strong>Live data unavailable</strong><p>{error}</p><small>No sample metrics are shown. Connect a Phase 17 admin API to populate this dashboard.</small></div></div> : null}
        <div className="metrics">{[['Users', overview?.users, Users], ['Active devices', overview?.activeDevices, Shield], ['Pending sync', overview?.pendingSyncOperations, Activity], ['Open conflicts', overview?.openConflicts, AlertTriangle]].map(([label, value, Icon]) => <article className="metric" key={String(label)}><div className="metric-icon"><Icon size={18} /></div><span className="muted">{label}</span><strong>{loading ? '—' : value ?? '—'}</strong></article>)}</div>
        <section className="panel"><div className="panel-heading"><div><h2>System status</h2><p className="muted">Only server-reported state is displayed.</p></div><span className={overview ? 'status good' : 'status neutral'}>{overview ? <><CheckCircle2 size={15} /> Connected</> : <><WifiOff size={15} /> Not connected</>}</span></div><div className="empty-state"><Database size={28} /><p>Detailed charts, user records, audit logs, and support workflows will appear after authenticated administrative endpoints are available.</p></div></section>
      </section>
    </main>
  </div>;
}
