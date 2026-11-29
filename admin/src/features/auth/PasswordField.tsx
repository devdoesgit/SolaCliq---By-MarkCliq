import { useState } from 'react';
import { TextField, type TextFieldProps } from '../../components';

/**
 * A password field with "Show password" on its label's line, or inside
 * the field when the label is hidden.
 */
export function PasswordField(props: Omit<TextFieldProps, 'type'>) {
  const [visible, setVisible] = useState(false);
  return (
    <div className={props.hideLabel ? 'password password-inside' : 'password'}>
      <TextField {...props} type={visible ? 'text' : 'password'} />
      <button
        type="button"
        className="password-show"
        aria-pressed={visible}
        onClick={() => setVisible((v) => !v)}
      >
        {visible ? 'Hide' : 'Show'}
        <span className={props.hideLabel ? 'visually-hidden' : undefined}> password</span>
      </button>
    </div>
  );
}
