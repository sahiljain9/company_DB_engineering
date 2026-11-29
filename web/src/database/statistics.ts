
import { getDatabase } from './engine'

export interface DatabaseStatistics {
  totalRecords: number
  totalTables: number
  totalSchemas: number
  totalEmployees: number
}

export async function getStatistics(): Promise<DatabaseStatistics> {
  const db = await getDatabase()

  const tables = await db.query<{
    table_schema: string
    table_name: string
  }>(`
    SELECT table_schema, table_name
    FROM information_schema.tables
    WHERE table_schema IN (
      'hr', 'finance', 'operations', 'audit'
    )
    AND table_type = 'BASE TABLE'
    ORDER BY table_schema, table_name;
  `)

  let totalRecords = 0

  for (const table of tables.rows) {
    const schema = '"' +
      table.table_schema.replace(/"/g, '""') + '"'

    const name = '"' +
      table.table_name.replace(/"/g, '""') + '"'

    const result = await db.query<{
      total: string
    }>(`
      SELECT COUNT(*) AS total
      FROM ${schema}.${name};
    `)

    totalRecords += Number(result.rows[0].total)
  }

  const schemas = await db.query<{
    total: string
  }>(`
    SELECT COUNT(*) AS total
    FROM information_schema.schemata
    WHERE schema_name IN (
      'hr', 'finance', 'operations', 'audit'
    );
  `)

  const employees = await db.query<{
    total: string
  }>(`
    SELECT COUNT(*) AS total
    FROM hr.employees;
  `)

  return {
    totalRecords,
    totalTables: tables.rows.length,
    totalSchemas: Number(schemas.rows[0].total),
    totalEmployees: Number(employees.rows[0].total),
  }
}
