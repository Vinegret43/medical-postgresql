import { requireRole } from '#lib/server/auth.js';
import { getAllProcedures } from '#lib/server/doc.js';
import { countProcedures } from '#lib/server/procedures.js';

export async function load(event) {
	requireRole('doctor', event);
	const [procedures, total] = await Promise.all([getAllProcedures(), countProcedures()]);

	return { procedures, total };
}
