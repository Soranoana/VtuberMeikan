import { pool } from './db';
import { developmentWrites, HttpError, testActor } from './http';

export async function localAccount(body?: unknown) {
  if (!developmentWrites()) throw new HttpError(403, 'この環境では利用できません。');
  let name: string | null = null;
  let hidden = false;
  if (body !== undefined) {
    const input = body as {userName?: unknown; nameHidden?: unknown} | null;
    if (!input || typeof input.userName !== 'string' || typeof input.nameHidden !== 'boolean')
      throw new HttpError(400, 'ユーザー名と表示設定を確認してください。');
    name = input.userName.trim() || null;
    if (name && (Array.from(name).length > 64 || name.includes('\0')))
      throw new HttpError(400, 'ユーザー名は64文字以内で入力してください。');
    hidden = input.nameHidden;
  }
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const actor = await testActor(client);
    // 利用者行をロックした後に、有効な開発用ユーザーか再確認する。
    await client.query('SELECT 1 FROM users WHERE users_sequence_id=$1 FOR UPDATE', [actor]);
    await testActor(client);
    if (body !== undefined) await client.query(`UPDATE users SET user_name=$2,user_name_hidden_flag=$3
      WHERE users_sequence_id=$1 AND (user_name IS DISTINCT FROM $2 OR user_name_hidden_flag IS DISTINCT FROM $3)`, [actor,name,hidden]);
    const result = await client.query(`SELECT COALESCE(user_name,'') AS "userName",
      user_name_hidden_flag AS "nameHidden",register_date AS "registeredAt" FROM users WHERE users_sequence_id=$1`, [actor]);
    await client.query('COMMIT');
    return result.rows[0];
  } catch(error) { await client.query('ROLLBACK'); throw error; }
  finally { client.release(); }
}
