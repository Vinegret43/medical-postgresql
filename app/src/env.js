import { defineEnvVars } from '@sveltejs/kit/env';

export const variables = defineEnvVars({
	DATABASE_URL: {
		description: 'Строка подключения к базе данных медицинского сервиса PostgreSQL'
	},
	AUTH_BYPASS: {
		description: 'Отключить проверку пароля/TOTP для существующих пользователей (1/true/yes)',
		schema: (value) => ['1', 'true', 'yes'].includes(String(value ?? '').toLowerCase())
	}
});
