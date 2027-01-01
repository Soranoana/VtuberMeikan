import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, requireLocalWrite } from '../../server/http';
import { myLikeSummary } from '../../server/like-summary';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (req.method !== 'GET') {res.setHeader('Allow','GET');return res.status(405).end();}
  try {requireLocalWrite(req);return res.json(await myLikeSummary());}
  catch(error) {return apiError(res,error);}
}
