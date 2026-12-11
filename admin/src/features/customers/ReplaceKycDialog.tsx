import { useRef, useState } from 'react';
import { api } from '../../api/client';
import { ApiProblem, unwrap } from '../../api/problem';
import { useOrg } from '../../app/org';
import { ActionDialog } from '../../components';
import { KycFilePicker } from './KycFilePicker';
import { uploadKycFiles, type Kind, type KycSelection } from './kycUpload';

export function ReplaceKycDialog({
  customerId,
  kind,
  title,
  onClose,
}: {
  customerId: string;
  kind: Kind;
  title: string;
  onClose: () => void;
}) {
  const { orgId } = useOrg();
  const [files, setFiles] = useState<KycSelection[]>([]);
  const [uploading, setUploading] = useState(false);
  const uploaded = useRef(new Map<File, string>());
  return (
    <ActionDialog
      title={`Replace ${title}`}
      body="Add the complete new set of files for this document. It will go back into review."
      confirm="Save replacement"
      done="Replacement sent for review."
      validate={() => ({ files: files.length ? undefined : 'Add at least one file.' })}
      onClose={onClose}
      refresh={['org', orgId]}
      run={async () => {
        setUploading(true);
        try {
          const batch = await uploadKycFiles(orgId, files, uploaded.current);
          await unwrap(
            api.PUT('/orgs/{org_id}/admin/customers/{customer_id}/documents/{kind}', {
              params: { path: { org_id: orgId, customer_id: customerId, kind } },
              body: { files: batch },
            }),
          );
        } catch (error) {
          if (error instanceof ApiProblem && error.fields.files) uploaded.current.clear();
          throw error;
        } finally {
          setUploading(false);
        }
      }}
    >
      {(errors) => (
        <fieldset className="registration-document-fields" disabled={uploading}>
          <KycFilePicker
            label={title}
            files={files}
            onChange={setFiles}
            aadhaar={kind === 'aadhaar'}
            error={errors.files}
          />
        </fieldset>
      )}
    </ActionDialog>
  );
}
