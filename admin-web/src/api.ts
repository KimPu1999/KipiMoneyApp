export type Overview = {
  users: number;
  activeDevices: number;
  pendingSyncOperations: number;
  openConflicts: number;
  generatedAt: string;
};

export class AdminApiError extends Error {
  constructor(message: string, readonly status?: number) { super(message); }
}

const baseUrl = (import.meta.env.VITE_ADMIN_API_URL as string | undefined)?.replace(/\/$/, '') ?? '/api/admin/v1';

export async function getOverview(signal?: AbortSignal): Promise<Overview> {
  const response = await fetch(`${baseUrl}/overview`, { credentials: 'include', headers: { Accept: 'application/json' }, signal });
  if (response.status === 401 || response.status === 419) throw new AdminApiError('Administrator authentication is required.', response.status);
  if (!response.ok) throw new AdminApiError(`Admin API unavailable (${response.status}).`, response.status);
  const body: unknown = await response.json();
  if (!isOverview(body)) throw new AdminApiError('Admin API returned an invalid overview.');
  return body;
}

function isOverview(value: unknown): value is Overview {
  if (!value || typeof value !== 'object') return false;
  const item = value as Record<string, unknown>;
  return ['users', 'activeDevices', 'pendingSyncOperations', 'openConflicts'].every((key) => typeof item[key] === 'number') && typeof item.generatedAt === 'string';
}
