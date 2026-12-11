import { api } from '../../api/client';
import { unwrap } from '../../api/problem';
import type { components } from '../../api/schema';
import { putSignedFile } from '../../lib/signedUpload';

type ContentType = components['schemas']['UploadCreate']['content_type'];
export type DocumentFile = components['schemas']['DocumentFile'];
export type Kind = components['schemas']['KycKind'];
export type KycSelection = { file: File; side?: DocumentFile['side'] };

const extensions: Record<string, ContentType> = {
  pdf: 'application/pdf',
  jpg: 'image/jpeg',
  jpeg: 'image/jpeg',
  png: 'image/png',
};
export const MAX_FILES = 5;
const MAX_BYTES = 50 * 1024 * 1024;

function contentType(file: File) {
  const extension = file.name.split('.').at(-1)?.toLowerCase() ?? '';
  return (
    Object.values(extensions).find((type) => type === file.type) ??
    (!file.type && Object.hasOwn(extensions, extension) ? extensions[extension] : undefined)
  );
}

export function fileError(file: File) {
  if (!contentType(file)) return `Choose a JPEG, PNG or PDF for ${file.name}.`;
  if (file.size === 0 || file.size > MAX_BYTES)
    return `${file.name} must be between 1 byte and 50 MB.`;
}

export async function uploadKycFiles(
  orgId: string,
  files: KycSelection[],
  cache: Map<File, string>,
) {
  const uploaded: DocumentFile[] = [];
  for (const { file, side } of files) {
    let id = cache.get(file);
    if (!id) {
      const content_type = contentType(file);
      if (!content_type || fileError(file))
        throw new Error(`Choose a valid file for ${file.name}.`);
      const upload = await unwrap(
        api.POST('/orgs/{org_id}/uploads', {
          params: { path: { org_id: orgId } },
          body: { content_type, size_bytes: file.size, purpose: 'kyc' },
        }),
      );
      id = await putSignedFile(upload, file, `Could not upload ${file.name}. Try again.`);
      cache.set(file, id);
    }
    uploaded.push({ upload_id: id, side });
  }
  return uploaded;
}
