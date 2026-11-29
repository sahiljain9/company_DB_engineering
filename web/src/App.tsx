import SQLStudio from './components/SQLStudio'
import { useState } from 'react'
import {
  Database, LayoutDashboard, Terminal,
  Network, ShieldCheck, FlaskConical,
  ChartNoAxesCombined, GitBranch, ArrowUpRight,
  Layers, Table2, HardDrive, Menu, X,
  ChevronRight, Code2, Activity
} from 'lucide-react'

const navigation = [
  { name: 'Overview', icon: LayoutDashboard },
  { name: 'Database Explorer', icon: Database },
  { name: 'SQL Studio', icon: Terminal },
  { name: 'Architecture', icon: Network },
  { name: 'Analytics', icon: ChartNoAxesCombined },
  { name: 'Security', icon: ShieldCheck },
  { name: 'Testing', icon: FlaskConical },
]

const statistics = [
  { label: 'Target Records', value: '129K+', icon: HardDrive },
  { label: 'Relational Tables', value: '16', icon: Table2 },
  { label: 'Database Schemas', value: '04', icon: Layers },
  { label: 'Defined Test Cases', value: '50', icon: FlaskConical },
]

const schemas = [
  {
    name: 'Human Resources',
    schema: 'hr',
    description: 'Employee records, attendance, departments and workforce management.',
    tables: ['departments', 'employees', 'salary_history', 'attendance', 'leave_requests'],
  },
  {
    name: 'Finance & Payroll',
    schema: 'finance',
    description: 'Payroll calculations, financial reporting, expenses and budget management.',
    tables: ['salary_components', 'payroll', 'bonuses', 'deductions', 'expenses', 'department_budgets'],
  },
  {
    name: 'Business Operations',
    schema: 'operations',
    description: 'Project management, team assignments and operational analytics.',
    tables: ['projects', 'project_members', 'tasks', 'task_updates'],
  },
  {
    name: 'Audit & Governance',
    schema: 'audit',
    description: 'Database activity tracking, change history and accountability.',
    tables: ['activity_logs'],
  },
]

function App() {
  const [activePage, setActivePage] = useState('Overview')
  const [menuOpen, setMenuOpen] = useState(false)

  function navigate(page: string) {
    setActivePage(page)
    setMenuOpen(false)
  }

  return (
    <div className="app-shell">

      <aside className={`sidebar ${menuOpen ? 'sidebar-open' : ''}`}>

        <div className="brand">
          <div className="brand-icon">
            <Database size={25} strokeWidth={1.6} />
          </div>
          <div>
            <h2>Enterprise</h2>
            <span>DB STUDIO</span>
          </div>
        </div>

        <div className="workspace-label">WORKSPACE</div>

        <nav>
          {navigation.map(({ name, icon: Icon }) => (
            <button
              key={name}
              className={`nav-item ${activePage === name ? 'active' : ''}`}
              onClick={() => navigate(name)}
            >
              <Icon size={19} strokeWidth={1.6} />
              <span>{name}</span>
              {activePage === name && <ChevronRight size={15} />}
            </button>
          ))}
        </nav>

        <div className="sidebar-bottom">
          <div className="engine-card">
            <Database size={19} />
            <div>
              <strong>PostgreSQL</strong>
              <small>Engineering workspace</small>
            </div>
          </div>

          <a
            className="GitBranch-link"
            href="https://github.com/sahiljain9/company_DB_engineering"
            target="_blank"
            rel="noreferrer"
          >
            <GitBranch size={18} />
            View Repository
            <ArrowUpRight size={15} />
          </a>

          <p>ENTERPRISE DB STUDIO · V1.0</p>
        </div>

      </aside>

      <main className="main-content">

        <header className="topbar">
          <div className="breadcrumb">
            <button
              className="mobile-menu"
              onClick={() => setMenuOpen(!menuOpen)}
              aria-label="Toggle navigation"
            >
              {menuOpen ? <X /> : <Menu />}
            </button>
            Workspace <ChevronRight size={14} />
            <strong>{activePage}</strong>
          </div>

          <div className="environment">
            <Activity size={15} />
            Development workspace
          </div>
        </header>

        {activePage === 'Overview' && (
          <>
            <section className="hero">
              <div className="hero-content">
                <div className="eyebrow">
                  THE ART OF DATABASE ENGINEERING
                </div>

                <h1>
                  Intelligence,<br />
                  <em>by design.</em>
                </h1>

                <p>
                  An enterprise database engineering platform
                  built from scratch. Explore relational architecture,
                  advanced SQL and business intelligence.
                </p>

                <div className="hero-actions">
                  <button
                    className="primary-button"
                    onClick={() => navigate('SQL Studio')}
                  >
                    <Terminal size={18} />
                    Open SQL Studio
                    <ArrowUpRight size={16} />
                  </button>

                  <button
                    className="secondary-button"
                    onClick={() => navigate('Database Explorer')}
                  >
                    Explore Database
                  </button>
                </div>
              </div>

              <div className="hero-art">
                <div className="orbit orbit-one" />
                <div className="orbit orbit-two" />
                <div className="orbit orbit-three" />
                <div className="database-symbol">
                  <Database size={95} strokeWidth={0.8} />
                </div>
                <span>STRUCTURE · PRECISION · SCALE</span>
              </div>
            </section>

            <section className="stats-grid">
              {statistics.map(({ label, value, icon: Icon }) => (
                <article className="stat-card" key={label}>
                  <div className="stat-top">
                    <span>{label}</span>
                    <Icon size={20} strokeWidth={1.5} />
                  </div>
                  <strong>{value}</strong>
                  <small>Project specification</small>
                </article>
              ))}
            </section>

            <div className="section-heading">
              <div>
                <div className="eyebrow">CORE INFRASTRUCTURE</div>
                <h2>Database architecture</h2>
                <p>Four interconnected business domains.</p>
              </div>

              <button
                className="text-button"
                onClick={() => navigate('Architecture')}
              >
                View architecture <ArrowUpRight size={16} />
              </button>
            </div>

            <section className="schema-grid">
              {schemas.map(schema => (
                <article className="schema-card" key={schema.schema}>
                  <div className="schema-card-top">
                    <div className="schema-icon">
                      <Database size={23} strokeWidth={1.5} />
                    </div>
                    <span className="schema-tag">{schema.schema}</span>
                  </div>

                  <h3>{schema.name}</h3>
                  <p>{schema.description}</p>

                  <div className="schema-footer">
                    <span>{schema.tables.length} relational tables</span>
                    <button
                      aria-label={`Explore ${schema.name}`}
                      onClick={() => navigate('Database Explorer')}
                    >
                      <ArrowUpRight size={19} />
                    </button>
                  </div>
                </article>
              ))}
            </section>
          </>
        )}

        {activePage === 'Database Explorer' && (
          <>
            <div className="page-heading">
              <div className="eyebrow">RELATIONAL STRUCTURE</div>
              <h1>Database Explorer</h1>
              <p>Explore the defined schemas and tables.</p>
            </div>

            <section className="schema-grid">
              {schemas.map(schema => (
                <article className="schema-card" key={schema.schema}>
                  <h3>{schema.name}</h3>
                  <p>Schema: {schema.schema}</p>

                  <div className="table-list">
                    {schema.tables.map(table => (
                      <div className="table-item" key={table}>
                        <Table2 size={17} />
                        {schema.schema}.{table}
                      </div>
                    ))}
                  </div>
                </article>
              ))}
            </section>
          </>
        )}
        {activePage === 'SQL Studio' && <SQLStudio />}
        {activePage !== 'Overview' &&
          activePage !== 'Database Explorer' && (
          <section className="feature-panel">
            <div className="schema-icon">
              <Code2 size={30} />
            </div>
            <div className="eyebrow">ENTERPRISE WORKSPACE</div>
            <h1>{activePage}</h1>
            <p>
              This module is awaiting database integration.
              Live functionality will be connected in the next step.
            </p>

            <button
              className="primary-button"
              onClick={() => navigate('Overview')}
            >
              Return to Overview
            </button>
          </section>
        )}

        <footer className="footer">
          <span>Enterprise DB Studio</span>
          <span>Designed for precision. Engineered for scale.</span>
        </footer>

      </main>
    </div>
  )
}

export default App
