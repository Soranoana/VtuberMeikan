import { pool } from './db';
import { imageURL } from './images';
import { HttpError } from './http';
import type { PoolClient } from 'pg';
type DB = Pick<PoolClient, 'query'>;
export async function readRows(db: DB = pool, id?: string) {
  const result = await db.query(`SELECT to_jsonb(p) AS profile, to_jsonb(l) AS localized,
    g.group_name, s.activity_status_physical_name AS status_key,
    COALESCE((SELECT display_message FROM screen_word WHERE message_id_table='activity_status'
      AND message_id=p.activity_status AND language_physical_name=lang.language_sequence_id AND NOT soft_delete_flag), s.activity_status_physical_name) AS status_label,
    COALESCE((SELECT jsonb_agg(jsonb_build_object('image_id',i.images_contents_sequence_id,'display_order',pi.display_order,'object_name',i.gcs_object_name) ORDER BY pi.display_order)
      FROM profile_images pi JOIN images_contents i ON i.images_contents_sequence_id=pi.image_id
      WHERE pi.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT pi.soft_delete_flag AND NOT i.soft_delete_flag),'[]') AS images,
    COALESCE((SELECT jsonb_agg(jsonb_build_object('tag_id',t.tag_sequence_id,'label',t.tag) ORDER BY t.tag_sequence_id)
      FROM profile_tag pt JOIN tag t ON t.tag_sequence_id=pt.tag WHERE pt.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT pt.soft_delete_flag AND NOT t.soft_delete_flag),'[]') AS tags,
    COALESCE((SELECT jsonb_agg(activity ORDER BY activity) FROM profile_activity WHERE vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT soft_delete_flag),'[]') AS activities,
    COALESCE((SELECT jsonb_agg(jsonb_build_object('sns_link_id',sl.sns_link_sequence_id,'sns_icon',sl.sns_icon,'sns_link_label',sl.sns_link_label,'sns_url',sl.sns_url,'icon',ss.sns_name_physical_name) ORDER BY sl.sns_link_sequence_id)
      FROM sns_link sl LEFT JOIN sns_support ss ON ss.sns_support_sequence_id=sl.sns_icon AND NOT ss.soft_delete_flag
      WHERE sl.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT sl.soft_delete_flag),'[]') AS sns_links,
    COALESCE((SELECT jsonb_agg(jsonb_build_object('movie_link_id',movie_link_sequence_id,'url',url) ORDER BY movie_link_sequence_id) FROM movie_link WHERE vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT soft_delete_flag),'[]') AS movie_links,
    COALESCE((SELECT total_views::text FROM profile_view_stats WHERE vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT soft_delete_flag),'0') AS views,
    (SELECT count(*)::integer FROM likes WHERE likes_target_profile=p.vtuber_profiles_sequence_id AND likes_type='profile' AND NOT soft_delete_flag) AS likes,
    COALESCE((SELECT jsonb_agg(b.badge_physical_name ORDER BY b.badge_sequence_id) FROM profile_badges pb JOIN badge b ON b.badge_sequence_id=pb.badge_id WHERE pb.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND NOT pb.soft_delete_flag AND NOT b.soft_delete_flag),'[]') AS badges,
    to_char(p.update_datetime AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"') AS revision
    FROM vtuber_profiles p
    LEFT JOIN language lang ON lang.language_physical_name='japan' AND NOT lang.soft_delete_flag
    LEFT JOIN vtuber_profiles_lang l ON l.vtuber_profiles_id=p.vtuber_profiles_sequence_id AND l.lang=lang.language_sequence_id AND NOT l.soft_delete_flag
    LEFT JOIN join_group g ON g.join_group_sequence_id=p.join_group AND NOT g.soft_delete_flag
    JOIN activity_status s ON s.activity_status_sequence_id=p.activity_status
    WHERE NOT p.soft_delete_flag AND ($1::text IS NULL OR p.vtuber_profiles_id=$1 COLLATE "C")
    ORDER BY p.vtuber_profiles_sequence_id`, [id ?? null]);
  return result.rows;
}
export function toProfile(row: any) {
  const p = row.profile, l = row.localized || {};
  const birthdayDate = l.birthday_date || '';
  const birthday = l.birthday_type === 'date' && birthdayDate ? birthdayDate.replace(/^(\d{4})-(\d{2})-(\d{2})$/, (_: string, y: string, m: string, d: string) => `${y}年${Number(m)}月${Number(d)}日`) : l.birthday_text || '';
  const imageItems = row.images.map((i: any) => ({ imageId: i.image_id, displayOrder: i.display_order, url: imageURL(i.object_name) }));
  const debut = p.debut_date ? new Intl.DateTimeFormat('sv-SE', { timeZone: 'Asia/Tokyo', year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date(p.debut_date)) : '';
  return {
    id: p.vtuber_profiles_id, revision: row.revision, name: l.name || '', nickname: l.nickname || '', affiliation: row.group_name || '',
    birthday, birthdayType: l.birthday_type || '', birthdayDate, birthdayText: l.birthday_text || '', debut,
    bloodType: l.blood_type || '', height: l.height || '', weight: l.weight || '', residence: l.residence || '',
    favoriteThings: l.favorite || '', dislikedThings: l.dis_favorite || '', hobby: l.hobby || '', catchphrase: l.catchphrase || '',
    dream: l.dream || '', message: l.messages || '', oneWord: l.mutter || '', freeDescription: l.profile_detail || '',
    streamTag: p.stream_tag || '', fanartTag: p.fanart_tag || '', r18FanartTag: p.r18_fanart_tag || '',
    activityGenre: row.activities.join(', '), activityStatus: row.status_label, activityStatusKey: row.status_key,
    images: imageItems, imageUrls: imageItems.map((i: any) => i.url), imageUrl: imageItems[0]?.url || '',
    tags: row.tags.map((t: any) => t.label),
    snsLinks: row.sns_links.map((s: any) => ({ sequenceId: s.sns_link_id, icon: s.icon === 'twicas' ? 'twitcasting' : s.icon || 'none', label: s.sns_link_label || '', url: s.sns_url })),
    videoUrls: row.movie_links.map((m: any) => m.url), createdAt: p.create_datetime, updatedAt: p.update_datetime,
    viewCount: Number(row.views), likeCount: row.likes, badges: row.badges,
  };
}
export async function getProfiles() { return (await readRows()).map(toProfile); }
export async function getProfile(id: string, db: DB = pool) {
  const rows = await readRows(db, id);
  if (!rows.length) throw new HttpError(404, 'VTuberが見つかりません。');
  return toProfile(rows[0]);
}
export async function profileHistory(id: string) {
  const result = await pool.query(`SELECT pa.page_author_sequence_id::text AS id,
    CASE WHEN u.user_name_hidden_flag OR u.soft_delete_flag THEN '匿名' ELSE COALESCE(u.user_name,'匿名') END AS editor,
    pa.fix_datetime AS timestamp,
    (SELECT jsonb_agg(jsonb_build_object('field',se.message_id,'fieldLabel',COALESCE(sw.display_message,se.message_id),'oldValue',COALESCE(d.fix_before,''),'newValue',COALESCE(d.fix_after,'')) ORDER BY d.page_author_details_sequence_id)
      FROM page_author_details d JOIN screen_element se ON se.screen_element_sequence_id=d.fix_item
      LEFT JOIN screen_word sw ON sw.message_id_table='screen_element' AND sw.message_id=se.screen_element_sequence_id AND sw.language_physical_name=(SELECT language_sequence_id FROM language WHERE language_physical_name='japan') AND NOT sw.soft_delete_flag
      WHERE d.page_author_id=pa.page_author_sequence_id AND NOT d.soft_delete_flag) AS changes
    FROM page_author pa JOIN users u ON u.users_sequence_id=pa.user_id
    JOIN vtuber_profiles p ON p.vtuber_profiles_sequence_id=pa.vtuber_profiles_id
    WHERE p.vtuber_profiles_id=$1 COLLATE "C" AND NOT p.soft_delete_flag AND NOT pa.soft_delete_flag ORDER BY pa.fix_datetime DESC,pa.page_author_sequence_id DESC`, [id]);
  return result.rows;
}
