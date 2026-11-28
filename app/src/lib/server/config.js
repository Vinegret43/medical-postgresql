import { AUTH_BYPASS, DATABASE_URL } from '$app/env/private';

export const databaseUrl =
	DATABASE_URL ?? 'postgresql://postgres:CHANGE_ME@localhost:5432/medical_lfv21';

export const authBypass = AUTH_BYPASS;
