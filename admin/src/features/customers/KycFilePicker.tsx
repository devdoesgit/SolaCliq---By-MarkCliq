import { useId, useState } from 'react';
import { Button, SelectField } from '../../components';
import { fileError, MAX_FILES, type KycSelection } from './kycUpload';

export function KycFilePicker({
  label,
  files,
  onChange,
  required,
  aadhaar,
  error,
}: {
  label: string;
  files: KycSelection[];
  onChange: (files: KycSelection[]) => void;
  required?: boolean;
  aadhaar?: boolean;
  error?: string;
}) {
  const [fileProblem, setFileProblem] = useState<string>();
  const id = useId();
  const problem = fileProblem ?? error;
  return (
    <div className="kyc-picker">
      <input
        id={id}
        className="visually-hidden kyc-file-input"
        aria-labelledby={`${id}-label`}
        aria-invalid={problem ? true : undefined}
        aria-describedby={problem ? `${id}-error` : undefined}
        type="file"
        accept=".jpg,.jpeg,.png,.pdf,image/jpeg,image/png,application/pdf"
        multiple
        onChange={(event) => {
          const incoming = Array.from(event.currentTarget.files ?? []);
          event.currentTarget.value = '';
          if (!incoming.length) return;
          const next = [...files];
          for (const file of incoming) {
            const problem = fileError(file);
            if (problem) {
              setFileProblem(problem);
              return;
            }
            if (
              !next.some(
                ({ file: chosen }) =>
                  chosen.name === file.name &&
                  chosen.size === file.size &&
                  chosen.lastModified === file.lastModified,
              )
            ) {
              next.push({ file });
            }
          }
          if (next.length > MAX_FILES) {
            setFileProblem(`Choose up to ${MAX_FILES} files per document.`);
            return;
          }
          setFileProblem(undefined);
          onChange(next);
        }}
      />
      <label className="kyc-file-label" htmlFor={id}>
        <span id={`${id}-label`} className="t-label">
          {label} files{required ? ' (required)' : ''}
        </span>
        <span aria-hidden="true" className="sc-btn sc-btn-secondary sc-btn-compact">
          {files.length ? 'Add files' : 'Choose files'}
        </span>
      </label>
      {problem && (
        <p id={`${id}-error`} className="t-body-sm sc-field-error" role="alert">
          {problem}
        </p>
      )}
      {files.length > 0 && (
        <ul className="kyc-picked">
          {files.map(({ file, side }, index) => (
            <li key={`${file.name}/${file.size}/${file.lastModified}`}>
              <span className="kyc-picked-name">{file.name}</span>
              {aadhaar && (
                <SelectField
                  label="Side"
                  aria-label={`Side of ${file.name}`}
                  value={side ?? ''}
                  onChange={(e) => {
                    const value = e.target.value;
                    const side = value === 'front' || value === 'back' ? value : undefined;
                    onChange(
                      files.map((selected, at) =>
                        at === index ? { ...selected, side } : selected,
                      ),
                    );
                  }}
                >
                  <option value="">Unlabelled</option>
                  <option value="front">Front</option>
                  <option value="back">Back</option>
                </SelectField>
              )}
              <Button
                variant="ghost"
                compact
                aria-label={`Remove ${file.name}`}
                onClick={() => {
                  setFileProblem(undefined);
                  onChange(files.filter((_, at) => at !== index));
                }}
              >
                Remove
              </Button>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
