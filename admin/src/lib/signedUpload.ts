import { ApiProblem } from '../api/problem';
import type { components } from '../api/schema';

export async function putSignedFile(
  upload: components['schemas']['Upload'],
  file: File,
  message: string,
) {
  // The browser sends Content-Length when it streams the file.
  const headers = Object.fromEntries(
    Object.entries(upload.headers).filter(([key]) => key.toLowerCase() !== 'content-length'),
  );
  let response: Response;
  try {
    response = await fetch(upload.url, { method: upload.method, headers, body: file });
  } catch {
    throw new ApiProblem(0, 'network', message);
  }
  if (!response.ok) throw new ApiProblem(response.status, 'upload.failed', message);
  return upload.upload_id;
}
