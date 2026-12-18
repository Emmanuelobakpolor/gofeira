/** Thin client for the Gofeira Django API (backend/). */

const BASE = (import.meta.env.VITE_API_URL as string | undefined) ?? 'http://127.0.0.1:8000/api';

export type Role = 'buyer' | 'seller' | 'rider';

export interface ApiUser {
  id: number;
  email: string;
  full_name: string;
  role: Role;
  is_email_verified: boolean;
}

export interface Session {
  access: string;
  refresh: string;
  user: ApiUser;
}

export class ApiError extends Error {
  constructor(message: string, public status: number) {
    super(message);
  }
}

/** Turn a DRF error body ({detail} or {field: [msgs]}) into one readable line. */
function messageFrom(body: unknown): string {
  if (body && typeof body === 'object') {
    const b = body as Record<string, unknown>;
    if (typeof b.detail === 'string') return b.detail;
    const first = Object.values(b)[0];
    if (Array.isArray(first) && typeof first[0] === 'string') return first[0];
    if (typeof first === 'string') return first;
  }
  return 'Something went wrong. Please try again.';
}

async function post<T>(path: string, body: unknown): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`${BASE}/auth/${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
  } catch {
    throw new ApiError('Can’t reach the server. Check your connection.', 0);
  }
  const data = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(messageFrom(data), res.status);
  return data as T;
}

export type Purpose = 'signup' | 'reset';

export const authApi = {
  signup: (full_name: string, email: string, role: Role) => post<unknown>('signup/', { full_name, email, role }),
  resend: (email: string, purpose: Purpose) => post<unknown>('otp/resend/', { email, purpose }),
  verify: (email: string, purpose: Purpose, code: string) =>
    post<{ token: string }>('otp/verify/', { email, purpose, code }).then((r) => r.token),
  setPassword: (token: string, password: string) => post<Session>('password/set/', { token, password }),
  login: (email: string, password: string) => post<Session>('login/', { email, password }),
  forgot: (email: string) => post<unknown>('password/forgot/', { email }),
  reset: (token: string, password: string) => post<unknown>('password/reset/', { token, password }),
};

/**
 * Values that must survive between signup steps but never touch storage:
 * the password a seller typed on the first screen, and the token that proves
 * the code was verified.
 */
export const pending: { password: string; token: string } = { password: '', token: '' };
