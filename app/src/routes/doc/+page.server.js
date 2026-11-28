import { requireRole } from '#lib/server/auth.js';
import { getMyProcedures } from '#lib/server/doc.js';
import { countProcedures } from '#lib/server/procedures.js';

export async function load(event) {
	const user = requireRole('doctor', event);
	const [procedures, total] = await Promise.all([
		getMyProcedures(user.subjectId),
		countProcedures({ license: user.subjectId })
	]);

	return { procedures, total };
}
