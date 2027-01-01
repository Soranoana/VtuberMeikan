import { pool } from './db';
import { HttpError, testActor } from './http';
import { positiveId } from './interactions';

type Kind = 'reports' | 'delete-requests';
export async function reportReasons(kind: Kind) {
  const table = kind === 'reports' ? 'report_reason' : 'delete_request_reason';
  const result = await pool.query(`SELECT r.${table}_sequence_id::text AS id, s.display_message AS label
    FROM ${table} r JOIN screen_word s ON s.message_id=r.${table}_sequence_id
    AND s.message_id_table=$1 AND NOT s.soft_delete_flag
    JOIN language l ON l.language_sequence_id=s.language_physical_name
    AND l.language_physical_name='japan' AND NOT l.soft_delete_flag
    WHERE NOT r.soft_delete_flag ORDER BY r.${table}_sequence_id`,[table]);
  return {reasons:result.rows};
}
export async function saveReport(publicId: string, kind: Kind, body: any) {
  if (!body || !['number','string'].includes(typeof body.reasonId)) throw new HttpError(400,'理由を選択してください。');
  const reason = positiveId(String(body.reasonId));
  if (typeof body.detail !== 'string' || !body.detail.trim() || body.detail.includes('\0')) throw new HttpError(400,'詳細を入力してください。');
  let editId: number | undefined;
  if (body.editId !== undefined) {
    if (kind !== 'reports' || !['number','string'].includes(typeof body.editId)) throw new HttpError(400,'編集履歴IDを確認してください。');
    editId = positiveId(String(body.editId));
  }
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const profile = await client.query(`SELECT vtuber_profiles_sequence_id FROM vtuber_profiles
      WHERE vtuber_profiles_id=$1 COLLATE "C" AND NOT soft_delete_flag FOR UPDATE`,[publicId]);
    if (!profile.rowCount) throw new HttpError(404,'VTuberが見つかりません。');
    const actor = await testActor(client), profileId = profile.rows[0].vtuber_profiles_sequence_id;
    if (editId !== undefined) {
      const history = await client.query(`SELECT 1 FROM page_author WHERE page_author_sequence_id=$1
        AND vtuber_profiles_id=$2 AND NOT soft_delete_flag FOR UPDATE`,[editId,profileId]);
      if (!history.rowCount) throw new HttpError(404,'編集履歴が見つかりません。');
    }
    const table = kind === 'reports' ? 'report_reason' : 'delete_request_reason';
    const valid = await client.query(`SELECT ${table}_sequence_id FROM ${table} WHERE ${table}_sequence_id=$1 AND NOT soft_delete_flag FOR SHARE`,[reason]);
    if (!valid.rowCount) throw new HttpError(400,'有効な理由を選択してください。');
    if (kind === 'delete-requests') {
      const pending = await client.query(`SELECT 1 FROM profile_delete_requests WHERE user_id=$1 AND vtuber_profiles_id=$2 AND status='pending'`,[actor,profileId]);
      if (pending.rowCount) throw new HttpError(409,'このプロフィールは削除申請中です。判断が完了するまでお待ちください。');
    }
    const result = editId !== undefined
      ? await client.query(`INSERT INTO page_author_reports(user_id,page_author_id,report_reason_physical_name,report_detail)
          VALUES($1,$2,$3,$4) RETURNING page_author_reports_sequence_id::text AS id`,[actor,editId,reason,body.detail.trim()])
      : kind === 'reports'
      ? await client.query(`INSERT INTO profile_report(user_id,vtuber_profiles_id,report_reason_physical_name,report_detail)
          VALUES($1,$2,$3,$4) RETURNING profile_report_sequence_id::text AS id`,[actor,profileId,reason,body.detail.trim()])
      : await client.query(`INSERT INTO profile_delete_requests(user_id,vtuber_profiles_id,delete_request_reason_id,request_detail)
          VALUES($1,$2,$3,$4) RETURNING profile_delete_requests_sequence_id::text AS id,status`,[actor,profileId,reason,body.detail.trim()]);
    await client.query('COMMIT');
    return result.rows[0];
  } catch(error) { await client.query('ROLLBACK'); throw error; }
  finally { client.release(); }
}
