import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, HttpError, requireLocalWrite } from '../../../../server/http';
import { getLikes, saveLike } from '../../../../server/interactions';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  try {
    if (typeof req.query.id !== 'string') throw new HttpError(400,'IDを確認してください。');
    if (req.method === 'GET') return res.json(await getLikes(req.query.id));
    if (req.method === 'PUT') { requireLocalWrite(req); return res.json(await saveLike(req.query.id,req.body)); }
    res.setHeader('Allow','GET, PUT'); return res.status(405).end();
  } catch(error) { return apiError(res,error); }
}
