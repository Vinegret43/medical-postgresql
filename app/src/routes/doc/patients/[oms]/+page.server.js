import { error } from '@sveltejs/kit';
import { requireRole } from '#lib/server/auth.js';
import { getPatient, getPatientProcedures } from '#lib/server/doc.js';
import { countProcedures } from '#lib/server/procedures.js';

export async function load(event) {
	requireRole('doctor', event);
	const { oms } = event.params;

	if (!/^\d{1,19}$/.test(oms)) error(400, 'Некорректный номер полиса ОМС');

	const patient = await getPatient(oms);
	if (!patient) error(404, 'Пациент не найден');

	const [procedures, total] = await Promise.all([
		getPatientProcedures(oms),
		countProcedures({ oms })
	]);

	return { patient, procedures, total };
}
