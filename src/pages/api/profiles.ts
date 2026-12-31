import type { NextApiRequest, NextApiResponse } from 'next';
import { getProfiles } from '../../server/profile-read';
import { saveProfile } from '../../server/profile-write';
import { apiError, requireLocalWrite } from '../../server/http';
export const config = { api: { bodyParser: { sizeLimit: '80mb' } } };
export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  try {
    if (req.method === 'GET') return res.status(200).json(await getProfiles());
    if (req.method === 'POST') { requireLocalWrite(req); return res.status(201).json(await saveProfile(req.body)); }
    res.setHeader('Allow','GET, POST'); return res.status(405).json({message:'この操作には対応していません。'});
  } catch (error) { return apiError(res,error); }
}
