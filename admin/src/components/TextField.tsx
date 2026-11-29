import { useId, type InputHTMLAttributes } from 'react';
import { Icon, type IconName } from './Icon';

export interface TextFieldProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'id'> {
  /** Field label, sentence case. */
  label: string;
  /** Help text under the field. */
  help?: string;
  /** Error text; replaces help and marks the field invalid. */
  error?: string;
  /** Tabular figures: amounts, kW, readings. */
  numeric?: boolean;
  /** An icon inside the field, before the text. */
  icon?: IconName;
  /** Keep the label for screen readers only; the placeholder shows instead. */
  hideLabel?: boolean;
}

/** A labelled text field with help or error text wired for screen readers. */
export function TextField({
  label,
  help,
  error,
  numeric = false,
  icon,
  hideLabel = false,
  className,
  ...rest
}: TextFieldProps) {
  const id = useId();
  const noteId = `${id}-note`;
  const note = error ?? help;
  const input = (
    <input
      id={id}
      className={['sc-input', numeric && 'sc-input-num', className].filter(Boolean).join(' ')}
      inputMode={numeric ? 'decimal' : rest.inputMode}
      aria-invalid={error ? true : undefined}
      aria-describedby={note ? noteId : undefined}
      {...rest}
    />
  );
  return (
    <div className="sc-field">
      <label htmlFor={id} className={hideLabel ? 'visually-hidden' : 't-label'}>
        {label}
      </label>
      {icon ? (
        <div className="sc-input-icon">
          <Icon name={icon} />
          {input}
        </div>
      ) : (
        input
      )}
      {note && (
        <p
          id={noteId}
          className={`t-body-sm ${error ? 'sc-field-error' : 'sc-field-help'}`}
          role={error ? 'alert' : undefined}
        >
          {note}
        </p>
      )}
    </div>
  );
}
