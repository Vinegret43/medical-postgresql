import { pool } from './db.js';

/**
 * Counts procedures through the scalar SQL function in create_db.sql.
 * Filters stay inside SQL; the app only projects the returned value.
 */
export async function countProcedures({ oms = null, license = null } = {}) {
	const { rows } = await pool.query(
		`SELECT count_procedures(
			p_pat_oms => $1::int8,
			p_doc_license => $2::int8
		) AS total`,
		[oms, license]
	);

	return String(rows[0]?.total ?? 0);
}
