import type { NextApiRequest, NextApiResponse } from 'next';
import type { PoolClient } from 'pg';
export class HttpError extends Error { constructor(public status: number, message: string) { super(message); } }
export function developmentWrites() {
  return process.env.NODE_ENV === 'development' && process.env.ENABLE_LOCAL_TEST_USER === 'true';
}
export function requireLocalWrite(req: NextApiRequest) {
  if (!developmentWrites()) throw new HttpError(403, 'この環境では保存できません。');
  const host = req.headers.host || '';
  try {
    const hostname = new URL(`http://${host}`).hostname;
    if (!['localhost', '127.0.0.1', '[::1]'].includes(hostname) || req.headers['x-vtuber-request'] !== '1' ||
        (req.headers.origin && new URL(req.headers.origin).host !== host)) throw new Error();
  } catch { throw new HttpError(403, 'この操作は許可されていません。'); }
}
export async function testActor(client: PoolClient) {
  const result = await client.query(`SELECT u.users_sequence_id FROM users u JOIN user_role r
    ON r.user_role_sequence_id=u.user_role_physical_name
    WHERE u.user_id=$1 AND NOT u.soft_delete_flag AND NOT r.soft_delete_flag AND r.user_role_physical_name='dev'`,
    [process.env.LOCAL_TEST_USER_ID || 'u0000019']);
  if (!result.rowCount) throw new HttpError(403, '開発用ユーザーが見つかりません。');
  return result.rows[0].users_sequence_id as number;
}
export function apiError(res: NextApiResponse, error: any) {
  if (error instanceof HttpError) return res.status(error.status).json({ message: error.message });
  if (error.code === '23505') return res.status(409).json({ message: '同じIDまたは表示順位が既に使われています。' });
  if (['40001', '40P01'].includes(error.code)) return res.status(409).json({ message: '更新が重なりました。読み込み直して再度保存してください。' });
  console.error('Profile API failed', error.code || error.name);
  return res.status(500).json({ message: '保存または読み込みに失敗しました。時間をおいて再度お試しください。' });
}
