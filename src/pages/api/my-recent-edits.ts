import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, requireLocalWrite } from '../../server/http';
import { myRecentEdits } from '../../server/recent-edits';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (req.method !== 'GET') {res.setHeader('Allow','GET');return res.status(405).end();}
  try {requireLocalWrite(req);return res.json(await myRecentEdits());}
  catch(error) {return apiError(res,error);}
}
