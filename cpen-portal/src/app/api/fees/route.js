import pool from '@/lib/db';

export async function GET() {
  try {
    const result = await pool.query('SELECT get_outstanding_fees_json() AS fees');
    return Response.json(result.rows[0].fees);
  } catch (error) {
    console.error(error);
    return Response.json({ error: 'Failed to fetch outstanding fees' }, { status: 500 });
  }
}
