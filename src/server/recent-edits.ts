import { pool } from './db';
import { developmentWrites, HttpError, testActor } from './http';

export async function myRecentEdits() {
  if (!developmentWrites()) throw new HttpError(403,'この環境では利用できません。');
  const client = await pool.connect();
  try {
    const actor = await testActor(client);
    const result = await client.query(`SELECT id FROM (
      SELECT DISTINCT ON (p.vtuber_profiles_sequence_id) p.vtuber_profiles_id AS id,
        h.fix_datetime,h.page_author_sequence_id
      FROM page_author h JOIN vtuber_profiles p ON p.vtuber_profiles_sequence_id=h.vtuber_profiles_id
      WHERE h.user_id=$1 AND NOT h.soft_delete_flag AND NOT p.soft_delete_flag
      ORDER BY p.vtuber_profiles_sequence_id,h.fix_datetime DESC,h.page_author_sequence_id DESC
    ) recent ORDER BY fix_datetime DESC,page_author_sequence_id DESC LIMIT 10`,[actor]);
    return {profileIds:result.rows.map(row=>row.id)};
  } finally {client.release();}
}
