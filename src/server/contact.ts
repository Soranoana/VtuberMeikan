import { pool } from './db';
import { HttpError, testActor } from './http';

export async function saveContact(body: unknown) {
  const input=body as {email?:unknown;subject?:unknown;message?:unknown} | null;
  if (!input || typeof input.email!=='string' || typeof input.subject!=='string' || typeof input.message!=='string')
    throw new HttpError(400,'メールアドレス・件名・内容を入力してください。');
  const email=input.email.trim(),subject=input.subject.trim(),message=input.message.trim();
  if (!email || !subject || !message || [email,subject,message].some(value=>value.includes('\0')))
    throw new HttpError(400,'メールアドレス・件名・内容を入力してください。');
  // HTMLのメール入力と同じくASCIIの単一アドレス。到達可能性の検証はしない。
  if (Array.from(email).length>255 || !/^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)*$/.test(email))
    throw new HttpError(400,'有効なメールアドレスを255文字以内で入力してください。');
  if (Array.from(subject).length>255) throw new HttpError(400,'件名は255文字以内で入力してください。');
  const client=await pool.connect();
  try {
    await testActor(client);
    const result=await client.query(`INSERT INTO contact(mail_address,subject,contact_detail)
      VALUES($1,$2,$3) RETURNING contact_sequence_id::text AS id`,[email,subject,message]);
    return result.rows[0];
  } finally {client.release();}
}
