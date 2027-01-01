import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, requireLocalWrite, HttpError } from '../../server/http';
import { localAccount } from '../../server/account';

export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (!['GET','PUT'].includes(req.method || '')) { res.setHeader('Allow','GET, PUT');return res.status(405).end(); }
  try {
    requireLocalWrite(req);
    if (req.method === 'PUT' && req.body === undefined) throw new HttpError(400,'設定を指定してください。');
    return res.json(await localAccount(req.method === 'PUT' ? req.body : undefined));
  } catch(error) { return apiError(res,error); }
}
