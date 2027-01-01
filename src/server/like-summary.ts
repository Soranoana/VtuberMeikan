import { pool } from './db';
import { developmentWrites, HttpError, testActor } from './http';

export async function myLikeSummary() {
  if (!developmentWrites()) throw new HttpError(403,'この環境では利用できません。');
  const client = await pool.connect();
  try {
    const actor = await testActor(client);
    // 一つのスナップショットで件数と一覧を取得する。本人判定は編集対象の紐付けで行う。
    const result = await client.query(`WITH active AS (
      SELECT l.likes_do_user AS sender,l.likes_type,h.user_id AS editor,p.user_id AS owner,p.vtuber_profiles_id AS id
      FROM likes l JOIN users u ON u.users_sequence_id=l.likes_do_user AND NOT u.soft_delete_flag
      LEFT JOIN page_author h ON h.page_author_sequence_id=l.likes_target_edit AND NOT h.soft_delete_flag
      JOIN vtuber_profiles p ON p.vtuber_profiles_sequence_id=COALESCE(l.likes_target_profile,h.vtuber_profiles_id)
        AND NOT p.soft_delete_flag
      WHERE NOT l.soft_delete_flag
    ) SELECT
      count(*) FILTER (WHERE likes_type='edit' AND editor=$1 AND sender<>$1)::integer AS "totalReceived",
      count(*) FILTER (WHERE likes_type='edit' AND editor=$1 AND sender<>$1 AND sender=owner)::integer AS "ownerReceived",
      count(*) FILTER (WHERE likes_type='edit' AND sender=$1)::integer AS "sentEdits",
      COALESCE(array_agg(DISTINCT id ORDER BY id) FILTER (WHERE likes_type='profile' AND sender=$1),ARRAY[]::varchar[]) AS "likedProfileIds",
      COALESCE(array_agg(DISTINCT id ORDER BY id) FILTER (WHERE likes_type='edit' AND editor=$1 AND sender<>$1 AND sender=owner),ARRAY[]::varchar[]) AS "ownerProfileIds"
      FROM active`,[actor]);
    return result.rows[0];
  } finally {client.release();}
}
