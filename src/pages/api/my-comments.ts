import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError } from '../../server/http';
import { myComments, positiveId } from '../../server/interactions';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (req.method !== 'GET') { res.setHeader('Allow','GET');return res.status(405).end(); }
  try { return res.json(await myComments(req.query.before === undefined ? undefined : positiveId(req.query.before))); }
  catch(error) { return apiError(res,error); }
}
