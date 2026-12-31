import type { NextApiRequest, NextApiResponse } from 'next';
import { pool } from '../../server/db';
import { apiError, developmentWrites, testActor } from '../../server/http';
import { imageLimit } from '../../server/images';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  if (req.method !== 'GET') { res.setHeader('Allow','GET'); return res.status(405).end(); }
  res.setHeader('Cache-Control','no-store');
  let client;
  try {
    client = await pool.connect();
    const statuses = await client.query(`SELECT a.activity_status_physical_name AS value,COALESCE(w.display_message,a.activity_status_physical_name) AS label FROM activity_status a
      LEFT JOIN screen_word w ON w.message_id_table='activity_status' AND w.message_id=a.activity_status_sequence_id AND w.language_physical_name=(SELECT language_sequence_id FROM language WHERE language_physical_name='japan') AND NOT w.soft_delete_flag
      WHERE a.target='vtuber' AND NOT a.soft_delete_flag ORDER BY a.activity_status_sequence_id`);
    const sns = await client.query(`SELECT s.sns_name_physical_name AS value,COALESCE(w.display_message,s.sns_name_physical_name) AS label FROM sns_support s
      LEFT JOIN screen_word w ON w.message_id_table='sns_support' AND w.message_id=s.sns_support_sequence_id AND w.language_physical_name=(SELECT language_sequence_id FROM language WHERE language_physical_name='japan') AND NOT w.soft_delete_flag
      WHERE s.use_sns_link AND NOT s.soft_delete_flag ORDER BY s.sns_support_sequence_id`);
    let canWrite = false;
    let likedProfileIds: string[] = [];
    if (developmentWrites()) {
      const actor = await testActor(client); canWrite = true;
      const liked = await client.query(`SELECT p.vtuber_profiles_id AS id FROM likes l
        JOIN vtuber_profiles p ON p.vtuber_profiles_sequence_id=l.likes_target_profile
        WHERE l.likes_do_user=$1 AND NOT l.soft_delete_flag AND NOT p.soft_delete_flag`, [actor]);
      likedProfileIds = liked.rows.map(row=>row.id);
    }
    return res.json({canWrite,likedProfileIds,imageLimit:imageLimit(),activityStatuses:statuses.rows,snsOptions:sns.rows});
  } catch (error) { return apiError(res,error); } finally { client?.release(); }
}
