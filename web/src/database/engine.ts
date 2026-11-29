
import { PGlite } from '@electric-sql/pglite'

let databasePromise: Promise<PGlite> | null = null

const sqlFiles = [
  'create_schemas.sql',
  'departments.sql',
  'employees.sql',
  'salary_history.sql',
  'audit_logs.sql',
  'finance.sql',
  'operations.sql',
  'departments_data.sql',
  'employees_data.sql',
  'finance_data.sql',
  'operations_data.sql',
  'views.sql',
]

async function initializeDatabase(): Promise<PGlite> {
  const db = new PGlite()

  try {
    await db.waitReady

    for (const file of sqlFiles) {
      console.log(`Loading database: ${file}`)

      const response = await fetch(
        `${import.meta.env.BASE_URL}sql/${file}`
      )

      if (!response.ok) {
        throw new Error(`Unable to load ${file}`)
      }

      const sql = await response.text()

      try {
        await db.exec(sql)
      } catch (error) {
        throw new Error(
          `${file}: ${
            error instanceof Error
              ? error.message
              : String(error)
          }`
        )
      }
    }

    console.log('Enterprise database initialized')

    return db
  } catch (error) {
    await db.close()
    throw error
  }
}

export function getDatabase(): Promise<PGlite> {
  if (!databasePromise) {
    databasePromise = initializeDatabase().catch(error => {
      databasePromise = null
      throw error
    })
  }

  return databasePromise
}

export async function executeQuery(sql: string) {
  const db = await getDatabase()

  const start = performance.now()

  const result = await db.query(sql)

  return {
    rows: result.rows,
    fields: result.fields,
    executionTime: performance.now() - start,
    rowCount: result.rows.length,
  }
}
