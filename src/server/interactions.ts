import type { PoolClient } from 'pg';
import { pool } from './db';
import { developmentWrites, HttpError, testActor } from './http';

async function profileKey(client: PoolClient, publicId: string, lock = false) {
  const result = await client.query(`SELECT vtuber_profiles_sequence_id FROM vtuber_profiles
    WHERE vtuber_profiles_id=$1 COLLATE "C" AND NOT soft_delete_flag ${lock ? 'FOR SHARE' : ''}`, [publicId]);
  if (!result.rowCount) throw new HttpError(404, 'VTuberが見つかりません。');
  return result.rows[0].vtuber_profiles_sequence_id as number;
}
export function positiveId(value: unknown): number {
  if (typeof value !== 'string' || !/^[1-9]\d*$/.test(value) || Number(value) > 2147483647)
    throw new HttpError(400, 'IDの形式を確認してください。');
  return Number(value);
}
async function likeSummary(client: PoolClient, profileId: number, actor: number | null, editId?: number) {
  const target = editId === undefined ? 'likes_target_profile' : 'likes_target_edit';
  const result = await client.query(`SELECT count(*)::integer AS count,
    COALESCE(bool_or(likes_do_user=$2),false) AS liked FROM likes WHERE ${target}=$1 AND NOT soft_delete_flag`, [editId ?? profileId, actor]);
  return result.rows[0] as {count:number;liked:boolean};
}
export async function getLikes(publicId: string) {
  const client = await pool.connect();
  try {
    const profileId = await profileKey(client, publicId);
    const actor = developmentWrites() ? await testActor(client) : null;
    const edits = await client.query(`SELECT h.page_author_sequence_id::text AS id,
      count(l.likes_sequence_id)::integer AS count,COALESCE(bool_or(l.likes_do_user=$2),false) AS liked
      FROM page_author h LEFT JOIN likes l ON l.likes_target_edit=h.page_author_sequence_id AND NOT l.soft_delete_flag
      WHERE h.vtuber_profiles_id=$1 AND NOT h.soft_delete_flag GROUP BY h.page_author_sequence_id`, [profileId,actor]);
    return {profile:await likeSummary(client,profileId,actor), edits:edits.rows};
  } finally { client.release(); }
}
export async function saveLike(publicId: string, body: any) {
  if (!body || typeof body.liked !== 'boolean') throw new HttpError(400, 'いいねの状態を指定してください。');
  if (body.editId !== undefined && !['number','string'].includes(typeof body.editId)) throw new HttpError(400,'編集履歴IDを確認してください。');
  const editId = body.editId === undefined ? undefined : positiveId(String(body.editId));
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const profileId = await profileKey(client,publicId,true), actor = await testActor(client);
    if (editId !== undefined) {
      const history = await client.query(`SELECT page_author_sequence_id FROM page_author WHERE page_author_sequence_id=$1
        AND vtuber_profiles_id=$2 AND NOT soft_delete_flag FOR SHARE`,[editId,profileId]);
      if (!history.rowCount) throw new HttpError(404,'編集履歴が見つかりません。');
    }
    // 同じ利用者による操作を直列化する。再送はトグルせず、要求された状態を保存する。
    await client.query('SELECT users_sequence_id FROM users WHERE users_sequence_id=$1 FOR UPDATE',[actor]);
    const column = editId === undefined ? 'likes_target_profile' : 'likes_target_edit';
    const target = editId ?? profileId;
    if (body.liked) {
      await client.query(`INSERT INTO likes(likes_do_user,${column},likes_type,likes_datetime)
        VALUES($1,$2,$3,CURRENT_TIMESTAMP) ON CONFLICT(likes_do_user,${column}) DO UPDATE
        SET soft_delete_flag=FALSE,likes_datetime=CURRENT_TIMESTAMP WHERE likes.soft_delete_flag`,[actor,target,editId === undefined ? 'profile' : 'edit']);
    } else {
      await client.query(`UPDATE likes SET soft_delete_flag=TRUE WHERE likes_do_user=$1 AND ${column}=$2 AND NOT soft_delete_flag`,[actor,target]);
    }
    const result = await likeSummary(client,profileId,actor,editId);
    await client.query('COMMIT');
    return result;
  } catch(error) { await client.query('ROLLBACK'); throw error; }
  finally { client.release(); }
}
const commentColumns = `b.bbs_res_sequence_id::text AS id,b.res_text AS message,b.res_datetime AS timestamp,
  CASE WHEN u.user_name_hidden_flag OR u.soft_delete_flag THEN '匿名' ELSE COALESCE(u.user_name,'匿名') END AS "userName"`;
export async function getComments(publicId: string, before?: number) {
  const client = await pool.connect();
  try {
    const profileId = await profileKey(client,publicId);
    const result = await client.query(`SELECT ${commentColumns} FROM bbs_res b JOIN users u ON u.users_sequence_id=b.user_id
      WHERE b.vtuber_profiles_id=$1 AND NOT b.soft_delete_flag AND ($2::integer IS NULL OR b.bbs_res_sequence_id<$2)
      ORDER BY b.bbs_res_sequence_id DESC LIMIT 51`,[profileId,before ?? null]);
    const comments = result.rows.slice(0,50);
    return {comments,nextCursor:result.rows.length>50 ? comments[49].id : null};
  } finally { client.release(); }
}
export async function saveComment(publicId: string, body: any) {
  if (typeof body?.message !== 'string' || !body.message.trim() || body.message.includes('\0'))
    throw new HttpError(400,'コメントを入力してください。');
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const profileId = await profileKey(client,publicId,true), actor = await testActor(client);
    const inserted = await client.query(`INSERT INTO bbs_res(vtuber_profiles_id,user_id,res_text,res_datetime)
      VALUES($1,$2,$3,CURRENT_TIMESTAMP) RETURNING bbs_res_sequence_id`,[profileId,actor,body.message.trim()]);
    const result = await client.query(`SELECT ${commentColumns} FROM bbs_res b JOIN users u ON u.users_sequence_id=b.user_id
      WHERE b.bbs_res_sequence_id=$1`,[inserted.rows[0].bbs_res_sequence_id]);
    await client.query('COMMIT');
    return result.rows[0];
  } catch(error) { await client.query('ROLLBACK'); throw error; }
  finally { client.release(); }
}
export async function myComments(before?: number) {
  if (!developmentWrites()) throw new HttpError(403,'この環境では利用できません。');
  const client = await pool.connect();
  try {
    const actor = await testActor(client);
    const result = await client.query(`SELECT b.bbs_res_sequence_id::text AS id,b.res_text AS comment,b.res_datetime AS timestamp,
      p.vtuber_profiles_id AS "profileId",COALESCE(l.name,'名前未設定') AS "vtuberName"
      FROM bbs_res b JOIN vtuber_profiles p ON p.vtuber_profiles_sequence_id=b.vtuber_profiles_id AND NOT p.soft_delete_flag
      LEFT JOIN vtuber_profiles_lang l ON l.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT l.soft_delete_flag
        AND l.lang=(SELECT language_sequence_id FROM language WHERE language_physical_name='japan')
      WHERE b.user_id=$1 AND NOT b.soft_delete_flag AND ($2::integer IS NULL OR b.bbs_res_sequence_id<$2)
      ORDER BY b.bbs_res_sequence_id DESC LIMIT 51`,[actor,before ?? null]);
    const comments=result.rows.slice(0,50);
    return {comments,nextCursor:result.rows.length>50 ? comments[49].id : null};
  } finally { client.release(); }
}
