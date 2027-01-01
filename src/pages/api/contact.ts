import type { NextApiRequest, NextApiResponse } from 'next';
import { apiError, requireLocalWrite } from '../../server/http';
import { saveContact } from '../../server/contact';
export default async function handler(req: NextApiRequest,res: NextApiResponse) {
  res.setHeader('Cache-Control','no-store');
  if (req.method!=='POST') {res.setHeader('Allow','POST');return res.status(405).end();}
  try {requireLocalWrite(req);return res.status(201).json(await saveContact(req.body));}
  catch(error) {return apiError(res,error);}
}
