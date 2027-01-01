import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, requireLocalWrite, HttpError } from '../../server/http';
import { accountTheme } from '../../server/account-theme';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (!['GET','PUT'].includes(req.method || '')) {res.setHeader('Allow','GET, PUT');return res.status(405).end();}
  try {
    requireLocalWrite(req);
    if(req.method==='PUT' && req.body===undefined) throw new HttpError(400,'テーマを選択してください。');
    return res.json(await accountTheme(req.method==='PUT' ? req.body : undefined));
  } catch(error) {return apiError(res,error);}
}
