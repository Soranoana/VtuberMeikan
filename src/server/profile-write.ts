import { pool } from './db';
import { HttpError, testActor } from './http';
import { readRows, toProfile } from './profile-read';
import { stageImage, publishImage, discardImages, imageLimit, type StagedImage } from './images';
import type { PoolClient } from 'pg';

const localized = {
  name: ['name',128], nickname: ['nickname',128], blood_type: ['bloodType',16], height: ['height',16],
  weight: ['weight',32], residence: ['residence',32], mutter: ['oneWord',null], catchphrase: ['catchphrase',64],
  favorite: ['favoriteThings',64], dis_favorite: ['dislikedThings',64], hobby: ['hobby',64], dream: ['dream',64],
  messages: ['message',null], profile_detail: ['freeDescription',null],
} as const;
function text(value: unknown, label: string, limit?: number | null, required = false): string | null {
  if (value == null || value === '') { if (required) throw new HttpError(400, `${label}を入力してください。`); return null; }
  if (typeof value !== 'string') throw new HttpError(400, `${label}の形式を確認してください。`);
  const s = value.trim();
  if (!s) { if (required) throw new HttpError(400, `${label}を入力してください。`); return null; }
  if (s.includes('\0') || (limit && Array.from(s).length > limit)) throw new HttpError(400, `${label}は${limit || '有効な'}文字以内で入力してください。`);
  return s;
}
function date(value: unknown, label: string) {
  const s = text(value,label,10);
  if (s && (s.startsWith('0000-') || !/^\d{4}-\d{2}-\d{2}$/.test(s) || !Number.isFinite(Date.parse(s)) || new Date(s).toISOString().slice(0,10)!==s)) throw new HttpError(400, `${label}には正しい日付を入力してください。`);
  return s;
}
function url(value: unknown) {
  const s = text(value,'URL',4096,true)!;
  try { const parsed = new URL(s); if (!['http:','https:'].includes(parsed.protocol) || parsed.username || parsed.password) throw new Error(); }
  catch { throw new HttpError(400,'URLはhttpまたはhttpsで入力してください。'); }
  return s;
}
function list(value: unknown, label: string, limit: number): any[] {
  if (!Array.isArray(value) || value.length > limit) throw new HttpError(400, `${label}は${limit}件以内にしてください。`);
  return value;
}
function snapshot(row: any): Record<string,string|null> {
  if (!row) return {};
  const p = row.profile, l = row.localized || {};
  const arr = (v: any[]) => v.length ? JSON.stringify(v) : null;
  return {
    profile_url_id:p.vtuber_profiles_id, profile_user_id:p.user_id == null ? null : String(p.user_id),
    join_group:p.join_group == null ? null : String(p.join_group), debut_date:p.debut_date,
    activity_status:String(p.activity_status), stream_tag:p.stream_tag, fanart_tag:p.fanart_tag, r18_fanart_tag:p.r18_fanart_tag,
    ...Object.fromEntries([...Object.keys(localized),'birthday_type','birthday_date','birthday_text'].map(k => [k,l[k] ?? null])),
    activity:arr(row.activities), tag:arr(row.tags),
    sns_links:arr(row.sns_links.map(({sns_link_id,sns_icon,sns_link_label,sns_url}:any)=>({sns_link_id,sns_icon,sns_link_label,sns_url}))),
    movie_links:arr(row.movie_links), profile_images:arr(row.images.map(({image_id,display_order}:any)=>({image_id,display_order}))),
  };
}
async function groupId(db: PoolClient, name: string | null) {
  if (!name) return null;
  await db.query('INSERT INTO join_group(group_name) VALUES($1) ON CONFLICT(group_name) DO NOTHING',[name]);
  const r = await db.query('SELECT join_group_sequence_id FROM join_group WHERE group_name=$1 AND NOT soft_delete_flag',[name]);
  if (!r.rowCount) throw new HttpError(400,'この所属名は使用できません。');
  return r.rows[0].join_group_sequence_id;
}
export async function saveProfile(payload: any, currentId?: string) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) throw new HttpError(400,'入力内容を確認してください。');
  const client = await pool.connect(); const staged: StagedImage[] = []; let committed = false;
  try {
    await client.query('BEGIN'); await client.query("SET LOCAL TIME ZONE 'Asia/Tokyo'");
    const actor = await testActor(client);
    let before: any;
    if (currentId !== undefined) {
      const locked = await client.query(`SELECT vtuber_profiles_sequence_id,to_char(update_datetime AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"') AS revision FROM vtuber_profiles WHERE vtuber_profiles_id=$1 COLLATE "C" AND NOT soft_delete_flag FOR UPDATE`,[currentId]);
      if (!locked.rowCount) throw new HttpError(404,'VTuberが見つかりません。');
      if (payload.revision !== locked.rows[0].revision) throw new HttpError(409,'ほかの変更が保存されています。読み込み直してから編集してください。');
      before = (await readRows(client,currentId))[0];
    }
    const data = {...(before ? toProfile(before) : {}),...payload};
    const language = await client.query("SELECT language_sequence_id FROM language WHERE language_physical_name='japan' AND NOT soft_delete_flag");
    if (!language.rowCount) throw new Error('Japanese language master is missing');
    const lang = language.rows[0].language_sequence_id;
    const fields: Record<string,string|null> = {};
    for (const [col,[key,max]] of Object.entries(localized)) fields[col] = text(data[key],key,max,col==='name');
    const kind = data.birthdayType || null;
    if (kind !== null && !['date','free_text'].includes(kind)) throw new HttpError(400,'誕生日の入力形式を選択してください。');
    fields.birthday_type = kind;
    fields.birthday_date = kind === 'date' ? date(data.birthdayDate,'誕生日') : null;
    fields.birthday_text = kind === 'free_text' ? text(data.birthdayText,'誕生日',32,true) : null;
    if (kind === 'date' && !fields.birthday_date) throw new HttpError(400,'誕生日を入力してください。');
    const publicId = text(data.profileUrlId ?? currentId,'URL用ID',30);
    if (publicId && (/[^A-Za-z0-9_.·-]/.test(publicId) || !/[A-Za-z0-9]/.test(publicId))) throw new HttpError(400,'URL用IDは英数字を含め、記号は _ - . · を使用してください。');
    if (currentId && !publicId) throw new HttpError(400,'URL用IDを入力してください。');
    const debut = date(data.debut,'デビュー日');
    const status = await client.query("SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name=$1 AND target='vtuber' AND NOT soft_delete_flag",[data.activityStatusKey || 'ready']);
    if (!status.rowCount) throw new HttpError(400,'活動状態を選択してください。');
    const group = await groupId(client,text(data.affiliation,'所属',64));
    const shared = [group,debut ? debut+'T00:00:00+09:00' : null,status.rows[0].activity_status_sequence_id,text(data.streamTag,'配信タグ',128),text(data.fanartTag,'ファンアートタグ',128),text(data.r18FanartTag,'R18タグ',128)];
    let profileId: number, finalId: string;
    if (before) {
      profileId = before.profile.vtuber_profiles_sequence_id;
      const r = await client.query(`UPDATE vtuber_profiles SET join_group=$1,debut_date=$2,activity_status=$3,stream_tag=$4,fanart_tag=$5,r18_fanart_tag=$6,vtuber_profiles_id=$7 WHERE vtuber_profiles_sequence_id=$8 RETURNING vtuber_profiles_id`,[...shared,publicId,profileId]);
      finalId = r.rows[0].vtuber_profiles_id;
    } else {
      const r = await client.query(`INSERT INTO vtuber_profiles(join_group,debut_date,activity_status,stream_tag,fanart_tag,r18_fanart_tag,user_id,vtuber_profiles_id) VALUES($1,$2,$3,$4,$5,$6,$7,COALESCE($8,generate_vtuber_profiles_id())) RETURNING vtuber_profiles_sequence_id,vtuber_profiles_id`,[...shared,actor,publicId]);
      profileId = r.rows[0].vtuber_profiles_sequence_id; finalId = r.rows[0].vtuber_profiles_id;
    }
    const columns = Object.keys(fields);
    await client.query(`INSERT INTO vtuber_profiles_lang(vtuber_profiles_id,lang,${columns.join(',')}) VALUES($1,$2,${columns.map((_,i)=>'$'+(i+3)).join(',')}) ON CONFLICT(vtuber_profiles_id,lang) DO UPDATE SET ${columns.map(c=>`${c}=EXCLUDED.${c}`).join(',')},soft_delete_flag=FALSE`,[profileId,lang,...Object.values(fields)]);
    // 全一覧の更新は同じプロフィール行のロック内で行う。
    const images = list(data.images ?? [],'画像',imageLimit());
    const orders = new Set<number>(), ids = new Set<number>();
    const owned = new Set<number>((before?.images || []).map((i:any)=>i.image_id));
    const imageRows: {id:number;order:number}[] = [];
    for (const input of images) {
      if (!input || !Number.isInteger(input.displayOrder) || input.displayOrder<1 || input.displayOrder>2147483647 || orders.has(input.displayOrder)) throw new HttpError(400,'画像の表示順位は重複しない正の整数にしてください。');
      orders.add(input.displayOrder);
      let imageId:number;
      if (input.dataUrl !== undefined) {
        if (input.imageId !== undefined) throw new HttpError(400,'画像の指定を確認してください。');
        const image = await stageImage(input.dataUrl); staged.push(image);
        const inserted = await client.query(`INSERT INTO images_contents(user_id,gcs_bucket,gcs_object_name,content_type,width,height,file_size) VALUES($1,$2,$3,'image/webp',$4,$5,$6) RETURNING images_contents_sequence_id`,[actor,process.env.IMAGE_CONTENTS_BUCKET || 'local-contents',image.objectName,image.width,image.height,image.size]);
        imageId = inserted.rows[0].images_contents_sequence_id;
      } else {
        imageId = input.imageId;
        if (!Number.isSafeInteger(imageId) || !owned.has(imageId) || ids.has(imageId)) throw new HttpError(400,'この画像は使用できません。');
      }
      ids.add(imageId); imageRows.push({id:imageId,order:input.displayOrder});
    }
    // 論理削除行も順位UNIQUEの対象なので、既存行を一旦未使用の正数へ移動する。
    const links = await client.query('SELECT profile_images_sequence_id,display_order FROM profile_images WHERE vtuber_profiles_id=$1 ORDER BY profile_images_sequence_id',[profileId]);
    const used = new Set([...orders,...links.rows.map(r=>r.display_order)]);
    let temporaryOrder = 2147483647;
    for (const link of links.rows) {
      while (used.has(temporaryOrder)) temporaryOrder--;
      if (temporaryOrder<1) throw new HttpError(409,'画像の並べ替えに失敗しました。');
      await client.query('UPDATE profile_images SET display_order=$1,soft_delete_flag=TRUE WHERE profile_images_sequence_id=$2',[temporaryOrder,link.profile_images_sequence_id]);
      used.add(temporaryOrder--);
    }
    for (const item of imageRows) await client.query(`INSERT INTO profile_images(vtuber_profiles_id,image_id,display_order) VALUES($1,$2,$3) ON CONFLICT(vtuber_profiles_id,image_id) DO UPDATE SET display_order=EXCLUDED.display_order,soft_delete_flag=FALSE`,[profileId,item.id,item.order]);
    const tags = [...new Set(list(data.tags ?? [],'タグ',100).map(v=>text(v,'タグ',128,true)!))];
    await client.query('UPDATE profile_tag SET soft_delete_flag=TRUE WHERE vtuber_profiles_id=$1 AND NOT soft_delete_flag',[profileId]);
    for (const tag of tags) {
      await client.query('INSERT INTO tag(tag) VALUES($1) ON CONFLICT(tag) DO NOTHING',[tag]);
      const r = await client.query('SELECT tag_sequence_id FROM tag WHERE tag=$1 AND NOT soft_delete_flag',[tag]);
      if (!r.rowCount) throw new HttpError(400,'使用できないタグです。');
      await client.query('INSERT INTO profile_tag(vtuber_profiles_id,tag) VALUES($1,$2) ON CONFLICT(vtuber_profiles_id,tag) DO UPDATE SET soft_delete_flag=FALSE',[profileId,r.rows[0].tag_sequence_id]);
    }
    const activities = [...new Set((text(data.activityGenre,'活動ジャンル') || '').split(',').map(s=>s.trim()).filter(Boolean))].sort();
    await client.query('UPDATE profile_activity SET soft_delete_flag=TRUE WHERE vtuber_profiles_id=$1 AND NOT soft_delete_flag',[profileId]);
    for (const a of activities) {
      text(a,'活動ジャンル',16,true);
      await client.query('INSERT INTO profile_activity(vtuber_profiles_id,activity) VALUES($1,$2) ON CONFLICT(vtuber_profiles_id,activity) DO UPDATE SET soft_delete_flag=FALSE',[profileId,a]);
    }
    const previousSNS = [...(before?.sns_links || [])];
    await client.query('UPDATE sns_link SET soft_delete_flag=TRUE WHERE vtuber_profiles_id=$1 AND NOT soft_delete_flag',[profileId]);
    const usedSNS = new Set<number>();
    for (const link of list(data.snsLinks ?? [],'SNSリンク',100)) {
      if (!link || typeof link !== 'object') throw new HttpError(400,'SNSリンクの指定を確認してください。');
      const address = url(link.url), label = text(link.label,'SNSラベル',32);
      let iconId:number|null = null;
      const icon = link.icon === 'twitcasting' ? 'twicas' : link.icon;
      if (icon && !['none','globe','link'].includes(icon)) {
        const r = await client.query('SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name=$1 AND use_sns_link AND NOT soft_delete_flag',[icon]);
        if (!r.rowCount) throw new HttpError(400,'使用できないSNSアイコンです。');
        iconId = r.rows[0].sns_support_sequence_id;
      }
      const existing = link.sequenceId !== undefined ? previousSNS.find(s=>s.sns_link_id===link.sequenceId) : previousSNS.find(s=>!usedSNS.has(s.sns_link_id) && s.sns_url===address && s.sns_icon===iconId && s.sns_link_label===label);
      if (link.sequenceId !== undefined && (!existing || usedSNS.has(existing.sns_link_id))) throw new HttpError(400,'SNSリンクのIDを確認してください。');
      if (existing) {
        usedSNS.add(existing.sns_link_id);
        await client.query('UPDATE sns_link SET sns_icon=$1,sns_link_label=$2,sns_url=$3,soft_delete_flag=FALSE WHERE sns_link_sequence_id=$4',[iconId,label,address,existing.sns_link_id]);
      } else await client.query('INSERT INTO sns_link(vtuber_profiles_id,sns_icon,sns_link_label,sns_url) VALUES($1,$2,$3,$4)',[profileId,iconId,label,address]);
    }
    const previousMovies = [...(before?.movie_links || [])];
    await client.query('UPDATE movie_link SET soft_delete_flag=TRUE WHERE vtuber_profiles_id=$1 AND NOT soft_delete_flag',[profileId]);
    for (const input of list(data.videoUrls ?? [],'動画',12)) {
      const address = url(input), i = previousMovies.findIndex(m=>m.url===address);
      if (i>=0) {
        const [old] = previousMovies.splice(i,1);
        await client.query('UPDATE movie_link SET soft_delete_flag=FALSE WHERE movie_link_sequence_id=$1',[old.movie_link_id]);
      } else await client.query('INSERT INTO movie_link(vtuber_profiles_id,url) VALUES($1,$2)',[profileId,address]);
    }
    const after = (await readRows(client,finalId))[0], oldState = snapshot(before), newState = snapshot(after);
    const changes = Object.entries(newState).filter(([key,value])=>(oldState[key] ?? null)!==value);
    if (!changes.length) { await client.query('ROLLBACK'); return toProfile(before); }
    const event = await client.query("INSERT INTO page_author(user_id,vtuber_profiles_id,operation_type) VALUES($1,$2,$3) RETURNING page_author_sequence_id",[actor,profileId,before?'update':'create']);
    for (const [key,value] of changes) {
      const element = await client.query('SELECT screen_element_sequence_id FROM screen_element WHERE message_id=$1 AND NOT soft_delete_flag',[key]);
      if (!element.rowCount) throw new Error('Missing history item: '+key);
      const languageId = key in fields ? lang : null;
      await client.query('INSERT INTO page_author_details(page_author_id,fix_item,language_id,fix_before,fix_after) VALUES($1,$2,$3,$4,$5)',[event.rows[0].page_author_sequence_id,element.rows[0].screen_element_sequence_id,languageId,oldState[key] ?? null,value]);
    }
    for (const file of staged) await publishImage(file);
    await client.query('COMMIT'); committed = true;
    return toProfile(after);
  } catch (error) {
    try { await client.query('ROLLBACK'); } finally { if (!committed) await discardImages(staged); }
    throw error;
  } finally { client.release(); }
}
