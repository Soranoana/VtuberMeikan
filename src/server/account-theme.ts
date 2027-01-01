import { pool } from './db';
import { developmentWrites, HttpError, testActor } from './http';
import { positiveId } from './interactions';

export async function accountTheme(body?: unknown) {
  if (!developmentWrites()) throw new HttpError(403,'この環境では利用できません。');
  let themeId: number | undefined;
  if (body !== undefined) {
    const input = body as {themeId?:unknown} | null;
    if (!input || !['string','number'].includes(typeof input.themeId)) throw new HttpError(400,'テーマを選択してください。');
    themeId=positiveId(String(input.themeId));
  }
  const client=await pool.connect();
  try {
    await client.query('BEGIN');
    const actor=await testActor(client);
    await client.query('SELECT 1 FROM users WHERE users_sequence_id=$1 FOR UPDATE',[actor]);
    await testActor(client);
    if (themeId !== undefined) {
      const valid=await client.query('SELECT 1 FROM theme WHERE theme_sequence_id=$1 AND NOT soft_delete_flag FOR SHARE',[themeId]);
      if (!valid.rowCount) throw new HttpError(400,'有効なテーマを選択してください。');
      await client.query('UPDATE users SET disp_theme=$2 WHERE users_sequence_id=$1 AND disp_theme IS DISTINCT FROM $2',[actor,themeId]);
    }
    const current=await client.query('SELECT disp_theme::text AS "themeId" FROM users WHERE users_sequence_id=$1',[actor]);
    const options=await client.query(`SELECT t.theme_sequence_id::text AS id,t.theme_physical_name AS value,
      COALESCE(w.display_message,t.theme_physical_name) AS label FROM theme t
      LEFT JOIN screen_word w ON w.message_id_table='theme' AND w.message_id=t.theme_sequence_id AND NOT w.soft_delete_flag
        AND w.language_physical_name=(SELECT language_sequence_id FROM language WHERE language_physical_name='japan')
      WHERE NOT t.soft_delete_flag ORDER BY t.theme_sequence_id`);
    await client.query('COMMIT');
    return {...current.rows[0],options:options.rows};
  } catch(error) {await client.query('ROLLBACK');throw error;}
  finally {client.release();}
}
