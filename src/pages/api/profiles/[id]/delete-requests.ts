import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, HttpError, requireLocalWrite } from '../../../../server/http';
import { reportReasons, saveReport } from '../../../../server/reports';
export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  try {
    if (typeof req.query.id !== 'string') throw new HttpError(400,'IDを確認してください。');
    if (req.method === 'GET') return res.json(await reportReasons('delete-requests'));
    if (req.method === 'POST') { requireLocalWrite(req); return res.status(201).json(await saveReport(req.query.id,'delete-requests',req.body)); }
    res.setHeader('Allow','GET, POST'); return res.status(405).end();
  } catch(error) { return apiError(res,error); }
}
