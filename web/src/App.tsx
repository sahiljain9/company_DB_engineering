
import { useEffect, useState } from 'react'

import {
  Database,
  LayoutDashboard,
  Terminal,
  Network,
  ShieldCheck,
  FlaskConical,
  ChartNoAxesCombined,
  GitBranch,
  ArrowUpRight,
  Layers,
  Table2,
  HardDrive,
  Menu,
  X,
  ChevronRight,
  Code2,
  Activity,
  Users,
} from 'lucide-react'

import SQLStudio from './components/SQLStudio'

import { getStatistics } from './database/statistics'
import type { DatabaseStatistics } from './database/statistics'

const navigation = [
  { name: 'Overview', icon: LayoutDashboard },
  { name: 'Database Explorer', icon: Database },
  { name: 'SQL Studio', icon: Terminal },
  { name: 'Architecture', icon: Network },
  { name: 'Analytics', icon: ChartNoAxesCombined },
  { name: 'Security', icon: ShieldCheck },
  { name: 'Testing', icon: FlaskConical },
]

const schemas = [
  {
    name: 'Human Resources',
    schema: 'hr',
    description:
      'Employee records, attendance, departments and workforce management.',
    tables: [
      'departments',
      'employees',
      'salary_history',
      'attendance',
      'leave_requests',
    ],
  },
  {
    name: 'Finance & Payroll',
    schema: 'finance',
    description:
      'Payroll calculations, financial reporting, expenses and budget management.',
    tables: [
      'salary_components',
      'payroll',
      'bonuses',
      'deductions',
      'expenses',
      'department_budgets',
    ],
  },
  {
    name: 'Business Operations',
    schema: 'operations',
    description:
      'Project management, team assignments and operational analytics.',
    tables: [
      'projects',
      'project_members',
      'tasks',
      'task_updates',
    ],
  },
  {
    name: 'Audit & Governance',
    schema: 'audit',
    description:
      'Database activity tracking, change history and accountability.',
    tables: [
      'activity_logs',
    ],
  },
]

function App() {
  const [activePage, setActivePage] = useState('Overview')
  const [menuOpen, setMenuOpen] = useState(false)

  const [dbStats, setDbStats] =
    useState<DatabaseStatistics | null>(null)

  const [statsError, setStatsError] = useState('')
  const [statsLoading, setStatsLoading] = useState(true)

  // Load real database statistics

  useEffect(() => {
    if (activePage !== 'Overview') return

    let cancelled = false

    setStatsLoading(true)
    setStatsError('')

    getStatistics()
      .then(data => {
        if (!cancelled) {
          setDbStats(data)
        }
      })
      .catch(error => {
        if (!cancelled) {
          setDbStats(null)

          setStatsError(
            error instanceof Error
              ? error.message
              : String(error)
          )
        }
      })
      .finally(() => {
        if (!cancelled) {
          setStatsLoading(false)
        }
      })

    return () => {
      cancelled = true
    }
  }, [activePage])

  // Format database numbers

  function formatNumber(value: number | undefined) {
    return value === undefined
      ? '—'
      : value.toLocaleString('en-IE')
  }

  // Dynamic dashboard cards

  const statistics = [
    {
      label: 'Total Records',
      value: formatNumber(dbStats?.totalRecords),
      icon: HardDrive,
    },
    {
      label: 'Relational Tables',
      value: formatNumber(dbStats?.totalTables),
      icon: Table2,
    },
    {
      label: 'Database Schemas',
      value: formatNumber(dbStats?.totalSchemas),
      icon: Layers,
    },
    {
      label: 'Total Employees',
      value: formatNumber(dbStats?.totalEmployees),
      icon: Users,
    },
  ]

  function navigate(page: string) {
    setActivePage(page)
    setMenuOpen(false)

    window.scrollTo({
      top: 0,
      behavior: 'smooth',
    })
  }

  return (
    <div className="app-shell">

      {/* SIDEBAR */}

      <aside
        className={`sidebar ${
          menuOpen ? 'sidebar-open' : ''
        }`}
      >

        <div className="brand">

          <div className="brand-icon">
            <Database size={25} strokeWidth={1.6} />
          </div>

          <div>
            <h2>Enterprise</h2>
            <span>DB STUDIO</span>
          </div>

        </div>

        <div className="workspace-label">
          WORKSPACE
        </div>

        <nav>
          {navigation.map(({ name, icon: Icon }) => (
            <button
              key={name}
              className={`nav-item ${
                activePage === name ? 'active' : ''
              }`}
              onClick={() => navigate(name)}
              aria-current={
                activePage === name ? 'page' : undefined
              }
            >
              <Icon size={19} strokeWidth={1.6} />

              <span>{name}</span>

              {activePage === name && (
                <ChevronRight size={15} />
              )}
            </button>
          ))}
        </nav>

        <div className="sidebar-bottom">

          <div className="engine-card">
            <Database size={19} />

            <div>
              <strong>PostgreSQL</strong>
              <small>Browser database workspace</small>
            </div>
          </div>

          <a
            className="github-link"
            href="https://github.com/sahiljain9/company_DB_engineering"
            target="_blank"
            rel="noopener noreferrer"
          >
            <GitBranch size={18} />
            View Repository
            <ArrowUpRight size={15} />
          </a>

          <p>ENTERPRISE DB STUDIO · V1.0</p>

        </div>

      </aside>

      {/* MAIN CONTENT */}

      <main className="main-content">

        {/* TOPBAR */}

        <header className="topbar">

          <div className="breadcrumb">

            <button
              className="mobile-menu"
              onClick={() => setMenuOpen(!menuOpen)}
              aria-label="Toggle navigation"
              aria-expanded={menuOpen}
            >
              {menuOpen ? <X /> : <Menu />}
            </button>

            Workspace

            <ChevronRight size={14} />

            <strong>{activePage}</strong>

          </div>

          <div className="environment">

            <Activity size={15} />

            Browser SQL workspace

          </div>

        </header>

        {/* OVERVIEW PAGE */}

        {activePage === 'Overview' && (
          <>

            {/* HERO SECTION */}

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
                  built from scratch. Explore relational
                  architecture, advanced SQL and business
                  intelligence.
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
                    onClick={() =>
                      navigate('Database Explorer')
                    }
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

                <span>
                  STRUCTURE · PRECISION · SCALE
                </span>

              </div>

            </section>

            {/* DATABASE ERROR */}

            {statsError && (
              <div className="sql-error" role="alert">
                <Database size={19} />

                <span>
                  Database initialization error: {statsError}
                </span>
              </div>
            )}

            {/* DYNAMIC DATABASE STATISTICS */}

            <section className="stats-grid">

              {statistics.map(
                ({ label, value, icon: Icon }) => (

                  <article
                    className="stat-card"
                    key={label}
                  >

                    <div className="stat-top">

                      <span>{label}</span>

                      <Icon
                        size={20}
                        strokeWidth={1.5}
                      />

                    </div>

                    <strong>
                      {statsLoading ? '...' : value}
                    </strong>

                    <small>
                      {statsError
                        ? 'Database unavailable'
                        : statsLoading
                          ? 'Loading database...'
                          : 'Live database statistics'}
                    </small>

                  </article>

                )
              )}

            </section>

            {/* DATABASE ARCHITECTURE */}

            <div className="section-heading">

              <div>

                <div className="eyebrow">
                  CORE INFRASTRUCTURE
                </div>

                <h2>Database architecture</h2>

                <p>
                  Four interconnected business domains.
                </p>

              </div>

              <button
                className="text-button"
                onClick={() => navigate('Architecture')}
              >
                View architecture

                <ArrowUpRight size={16} />
              </button>

            </div>

            <section className="schema-grid">

              {schemas.map(schema => (

                <article
                  className="schema-card"
                  key={schema.schema}
                >

                  <div className="schema-card-top">

                    <div className="schema-icon">
                      <Database
                        size={23}
                        strokeWidth={1.5}
                      />
                    </div>

                    <span className="schema-tag">
                      {schema.schema}
                    </span>

                  </div>

                  <h3>{schema.name}</h3>

                  <p>{schema.description}</p>

                  <div className="schema-footer">

                    <span>
                      {schema.tables.length} planned tables
                    </span>

                    <button
                      aria-label={`Explore ${schema.name}`}
                      onClick={() =>
                        navigate('Database Explorer')
                      }
                    >
                      <ArrowUpRight size={19} />
                    </button>

                  </div>

                </article>

              ))}

            </section>

          </>
        )}

        {/* DATABASE EXPLORER */}

        {activePage === 'Database Explorer' && (
          <>

            <div className="page-heading">

              <div className="eyebrow">
                RELATIONAL STRUCTURE
              </div>

              <h1>Database Explorer</h1>

              <p>
                Explore the planned enterprise schemas
                and relational table structure.
              </p>

            </div>

            <section className="schema-grid">

              {schemas.map(schema => (

                <article
                  className="schema-card"
                  key={schema.schema}
                >

                  <div className="schema-card-top">

                    <div className="schema-icon">
                      <Database size={23} />
                    </div>

                    <span className="schema-tag">
                      {schema.schema}
                    </span>

                  </div>

                  <h3>{schema.name}</h3>

                  <p>{schema.description}</p>

                  <div className="table-list">

                    {schema.tables.map(table => (

                      <div
                        className="table-item"
                        key={table}
                      >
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

        {/* REAL SQL STUDIO */}

        {activePage === 'SQL Studio' && (
          <SQLStudio />
        )}

        {/* REMAINING MODULES */}

        {activePage !== 'Overview' &&
          activePage !== 'Database Explorer' &&
          activePage !== 'SQL Studio' && (

            <section className="feature-panel">

              <div className="schema-icon">
                <Code2 size={30} />
              </div>

              <div className="eyebrow">
                ENTERPRISE WORKSPACE
              </div>

              <h1>{activePage}</h1>

              <p>
                This module is awaiting database integration.
                Live functionality will be connected in the
                upcoming development phase.
              </p>

              <button
                className="primary-button"
                onClick={() => navigate('Overview')}
              >
                Return to Overview
              </button>

            </section>

          )}

        {/* FOOTER */}

        <footer className="footer">

          <span>Enterprise DB Studio</span>

          <span>
            Designed for precision. Engineered for scale.
          </span>

        </footer>

      </main>

    </div>
  )
}

export default App
