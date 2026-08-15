import { Pool } from 'pg';

// Create a new connection pool using the environment variable
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

export default pool;