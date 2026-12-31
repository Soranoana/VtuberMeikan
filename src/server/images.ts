import { randomUUID } from 'node:crypto';
import { mkdir, writeFile, rename, unlink } from 'node:fs/promises';
import path from 'node:path';
import sharp from 'sharp';
import { HttpError } from './http';
export const imageLimit = () => {
  const value = Number(process.env.PROFILE_IMAGE_LIMIT || 10);
  if (!Number.isSafeInteger(value) || value < 1) throw new Error('Invalid PROFILE_IMAGE_LIMIT');
  return value;
};
export function imageURL(objectName: string, kind: 'system' | 'contents' = 'contents') {
  const base = process.env[kind === 'system' ? 'IMAGE_SYSTEM_BASE_URL' : 'IMAGE_CONTENTS_BASE_URL'] || 'http://localhost:8081';
  return base.replace(/\/$/, '') + '/' + objectName.split('/').map(encodeURIComponent).join('/');
}
export type StagedImage = { temporary: string; final: string; objectName: string; width: number; height: number; size: number };
export async function stageImage(dataURL: unknown): Promise<StagedImage> {
  if (process.env.IMAGE_STORAGE_DRIVER !== 'local') throw new HttpError(503, '画像の保存先が設定されていません。');
  if (typeof dataURL !== 'string' || dataURL.length > 7 * 1024 * 1024) throw new HttpError(400, '画像は1枚5MB以下にしてください。');
  const match = /^data:(image\/(?:png|jpeg|webp));base64,([A-Za-z0-9+/]+={0,2})$/.exec(dataURL);
  if (!match) throw new HttpError(400, 'PNG・JPEG・WebPの画像を選択してください。');
  const buffer = Buffer.from(match[2], 'base64');
  if (buffer.length > 5 * 1024 * 1024 || !buffer.length) throw new HttpError(400, '画像は1枚5MB以下にしてください。');
  let result: { data: Buffer; info: { width: number; height: number; size: number } };
  try {
    const source = sharp(buffer, { limitInputPixels: 40_000_000, failOn: 'warning' });
    const metadata = await source.metadata();
    if (`image/${metadata.format}` !== match[1] || (metadata.pages || 1) > 1) throw new Error('Unsupported image');
    result = await source.rotate().webp({ quality: 90 }).toBuffer({ resolveWithObject: true });
  } catch { throw new HttpError(400, '画像を読み込めません。静止画のPNG・JPEG・WebPを選択してください。'); }
  const root = process.env.IMAGE_LOCAL_ROOT;
  if (!root || !path.isAbsolute(root)) throw new Error('IMAGE_LOCAL_ROOT must be absolute');
  const name = `${randomUUID()}.webp`;
  const objectName = `contents/profiles/${name}`;
  const temporary = path.join(root, '.staging', name);
  const final = path.join(root, objectName);
  await mkdir(path.dirname(temporary), { recursive: true });
  await mkdir(path.dirname(final), { recursive: true });
  await writeFile(temporary, result.data, { flag: 'wx' });
  return { temporary, final, objectName, width: result.info.width, height: result.info.height, size: result.info.size };
}
export async function publishImage(image: StagedImage) { await rename(image.temporary, image.final); }
export async function discardImages(images: StagedImage[]) {
  for (const image of images) for (const file of [image.temporary, image.final]) {
    try { await unlink(file); } catch (error: any) { if (error.code !== 'ENOENT') console.error('Image cleanup failed', error.code); }
  }
}
