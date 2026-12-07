import { execFileSync } from 'node:child_process';
import path from 'node:path';

export const BASE_URL = process.env.ADMIN_BASE_URL ?? 'http://localhost:8101';
export const MAILPIT_URL = process.env.MAILPIT_URL ?? 'http://localhost:8126';
// Repo root = two levels above e2e/admin; docker compose must run there.
export const REPO_ROOT = path.resolve(__dirname, '..', '..');

const composeEnv = {
  ...process.env,
  APP_PORT: process.env.APP_PORT ?? '8101',
  DB_PORT: process.env.DB_PORT ?? '5501',
  MAILPIT_UI_PORT: process.env.MAILPIT_UI_PORT ?? '8126',
  ADMINER_PORT: process.env.ADMINER_PORT ?? '8181',
};

export function artisan(args: string[]): string {
  return execFileSync(
    'docker',
    [
      'compose',
      '-p',
      process.env.COMPOSE_PROJECT ?? 'af1',
      // Optional: a compose env file (ports/secrets) for stacks started with --env-file.
      ...(process.env.COMPOSE_ENV_FILE ? ['--env-file', process.env.COMPOSE_ENV_FILE] : []),
      'exec',
      '-T',
      'app',
      'php',
      'artisan',
      ...args,
    ],
    { cwd: REPO_ROOT, env: composeEnv, encoding: 'utf8' },
  );
}

export function randomPassword(): string {
  return `Pw${Math.random().toString(36).slice(2, 10)}${Date.now().toString(36)}9x`;
}

interface MailSummary {
  ID: string;
  To: { Address: string }[];
  Subject: string;
}

/** Poll Mailpit until a mail to `to` arrives; returns the first http(s) link containing `/invite/`. */
export async function waitForInviteLink(to: string, notInclude: string[] = []): Promise<string> {
  const deadline = Date.now() + 100_000;
  while (Date.now() < deadline) {
    const res = await fetch(`${MAILPIT_URL}/api/v1/search?query=${encodeURIComponent(`to:${to}`)}`);
    const body = (await res.json()) as { messages: MailSummary[] };
    for (const m of body.messages ?? []) {
      const msg = (await (await fetch(`${MAILPIT_URL}/api/v1/message/${m.ID}`)).json()) as {
        Text: string;
        HTML: string;
      };
      const text = `${msg.Text}\n${msg.HTML}`.replace(/&amp;/g, '&');
      const match = text.match(/https?:\/\/[^\s"'<>)]*\/invite\/[^\s"'<>)\]]+/);
      if (match && !notInclude.includes(match[0])) return match[0];
    }
    await new Promise((r) => setTimeout(r, 1000));
  }
  throw new Error(`No invite mail for ${to} within 100s`);
}

/** Rewrite the host of an emailed link to the test baseURL (APP_URL inside the container may differ). */
export function toBase(link: string): string {
  const u = new URL(link);
  return `${BASE_URL}${u.pathname}${u.search}`;
}

export function createStudent(email: string, name: string, password: string): void {
  const php = String.raw`$u = \App\Models\User::factory()->create(['email'=>'${email}','name'=>'${name}','password'=>\Illuminate\Support\Facades\Hash::make('${password}')]); echo $u->id;`;
  // base64 keeps backslashes and quotes intact through docker/cmd argument parsing on Windows
  const b64 = Buffer.from(php).toString('base64');
  artisan(['tinker', `--execute=eval(base64_decode('${b64}'));`]);
}
