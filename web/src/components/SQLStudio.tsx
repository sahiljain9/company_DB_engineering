
import { useEffect, useState } from 'react'
import Editor from '@monaco-editor/react'
import {
  Play,
  Database,
  Clock,
  RotateCcw,
  Terminal,
  LoaderCircle,
  AlertCircle,
} from 'lucide-react'

import {
  getDatabase,
  executeQuery,
} from '../database/engine'

const examples = [
  {
    name: 'Employee Directory',
    sql: `SELECT *
FROM hr.employee_directory
LIMIT 20;`,
  },
  {
    name: 'Department Analytics',
    sql: `SELECT *
FROM hr.department_analytics;`,
  },
  {
    name: 'Monthly Payroll',
    sql: `SELECT
    pay_month,
    COUNT(*) AS employees,
    SUM(net_salary) AS total_payroll
FROM finance.payroll
GROUP BY pay_month
ORDER BY pay_month;`,
  },
  {
    name: 'Attendance Report',
    sql: `SELECT
    attendance_date,
    status,
    COUNT(*) AS employees
FROM hr.attendance
GROUP BY attendance_date, status
ORDER BY attendance_date;`,
  },
  {
    name: 'Project Overview',
    sql: `SELECT
    project_name,
    budget,
    status
FROM operations.projects
LIMIT 20;`,
  },
  {
    name: 'Advanced Window Function',
    sql: `SELECT
    first_name,
    department_id,
    salary,
    DENSE_RANK() OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
    ) AS salary_rank
FROM hr.employees
LIMIT 20;`,
  },
]

type QueryResult = Awaited<
  ReturnType<typeof executeQuery>
>

export default function SQLStudio() {
  const [sql, setSql] = useState(examples[0].sql)
  const [ready, setReady] = useState(false)
  const [running, setRunning] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] =
    useState<QueryResult | null>(null)

  useEffect(() => {
    let mounted = true

    getDatabase()
      .then(() => {
        if (mounted) setReady(true)
      })
      .catch(error => {
        if (mounted) setError(String(error))
      })

    return () => {
      mounted = false
    }
  }, [])

  async function runQuery() {
    if (!sql.trim() || running || !ready) return

    setRunning(true)
    setError('')
    setResult(null)

    try {
      const output = await executeQuery(sql)
      setResult(output)
    } catch (error) {
      setError(
        error instanceof Error
          ? error.message
          : String(error)
      )
    } finally {
      setRunning(false)
    }
  }

  return (
    <div className="sql-studio">

      <div className="page-heading">
        <div className="eyebrow">
          INTERACTIVE DATABASE WORKSPACE
        </div>

        <h1>SQL Studio</h1>

        <p>
          Write, execute and explore real PostgreSQL queries.
          Your database runs locally inside your browser.
        </p>
      </div>

      <div className="sql-status">
        <Database size={18} />

        {ready
          ? 'PostgreSQL engine connected'
          : error
            ? 'Database initialization failed'
            : 'Initializing enterprise database...'}

        {!ready && !error && (
          <LoaderCircle
            size={17}
            className="spinner"
          />
        )}
      </div>

      <div className="sql-examples">
        {examples.map(example => (
          <button
            key={example.name}
            className="secondary-button"
            onClick={() => setSql(example.sql)}
          >
            {example.name}
          </button>
        ))}
      </div>

      <section className="editor-panel">

        <div className="editor-toolbar">
          <div className="editor-title">
            <Terminal size={18} />
            query.sql
          </div>

          <div className="editor-actions">
            <button
              className="secondary-button"
              onClick={() => {
                setSql(examples[0].sql)
                setResult(null)
                if (ready) setError('')
              }}
              disabled={running}
            >
              <RotateCcw size={15} />
              Reset editor
            </button>

            <button
              className="primary-button"
              disabled={!ready || running || !sql.trim()}
              onClick={runQuery}
            >
              {running
                ? <LoaderCircle
                    size={17}
                    className="spinner"
                  />
                : <Play size={17} />}

              {running ? 'Executing...' : 'Run SQL'}
            </button>
          </div>
        </div>

        <Editor
          height="300px"
          language="sql"
          theme="vs"
          value={sql}
          onChange={value => setSql(value ?? '')}
          options={{
            fontSize: 14,
            minimap: { enabled: false },
            scrollBeyondLastLine: false,
            automaticLayout: true,
            padding: { top: 18 },
            wordWrap: 'on',
          }}
        />

      </section>

      {error && (
        <div className="sql-error">
          <AlertCircle size={19} />
          <span>{error}</span>
        </div>
      )}

      <section className="results-panel">

        <div className="results-header">
          <h3>Query results</h3>

          {result && (
            <div className="result-meta">
              <span>{result.rowCount} rows</span>
              <Clock size={14} />
              <span>
                {result.executionTime.toFixed(2)} ms
              </span>
            </div>
          )}
        </div>

        {!result && (
          <div className="empty-results">
            <Database size={32} strokeWidth={1} />
            <p>Execute a query to display results.</p>
          </div>
        )}

        {result && (
          <div className="results-scroll">
            <table className="results-table">
              <thead>
                <tr>
                  <th>#</th>
                  {result.fields.map((field, index) => (
                    <th key={index}>{field.name}</th>
                  ))}
                </tr>
              </thead>

              <tbody>
                {result.rows.slice(0, 500).map((row, index) => (
                  <tr key={index}>
                    <td>{index + 1}</td>

                    {result.fields.map((field, col) => {
                      const value = (
                        row as Record<string, unknown>
                      )[field.name]

                      return (
                        <td key={col}>
                          {value == null
                            ? 'NULL'
                            : typeof value === 'object'
                              ? JSON.stringify(value)
                              : String(value)}
                        </td>
                      )
                    })}
                  </tr>
                ))}
              </tbody>
            </table>

            {result.rowCount > 500 && (
              <p className="result-note">
                Showing first 500 returned rows.
              </p>
            )}
          </div>
        )}

      </section>

    </div>
  )
}
