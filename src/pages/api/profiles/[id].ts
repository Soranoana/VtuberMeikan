import type { NextApiRequest, NextApiResponse } from 'next';
import { getProfile, profileHistory } from '../../../server/profile-read';
import { saveProfile } from '../../../server/profile-write';
import { apiError, HttpError, requireLocalWrite } from '../../../server/http';
export const config = { api: { bodyParser: { sizeLimit: '80mb' } } };
export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  try {
    if (typeof req.query.id !== 'string') throw new HttpError(400,'IDを確認してください。');
    if (req.method === 'GET') {
      const profile = await getProfile(req.query.id);
      return res.status(200).json({...profile,editHistory:await profileHistory(req.query.id)});
    }
    if (req.method === 'PUT') { requireLocalWrite(req); return res.status(200).json(await saveProfile(req.body,req.query.id)); }
    // 直接削除ではなく、別途実装する削除申請・承認フローを使用する。
    res.setHeader('Allow','GET, PUT'); return res.status(405).json({message:'この操作は受け付けていません。削除は申請用APIをご利用ください。'});
  } catch (error) { return apiError(res,error); }
}
