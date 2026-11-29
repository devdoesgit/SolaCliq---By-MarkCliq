import { useState, type FormEvent } from 'react';
import { Link, useSearchParams } from 'react-router';
import { Button, Notice, TextField } from '../components';
import { AuthError } from '../features/auth/authErrors';
import { AuthLayout } from '../features/auth/AuthLayout';
import { PasswordField } from '../features/auth/PasswordField';
import { useLogin } from '../features/auth/session';
import { validateEmail, validateExistingPassword } from '../features/auth/validators';

export function LoginPage() {
  const [params] = useSearchParams();
  const login = useLogin();
  const [email, setEmail] = useState(params.get('email') ?? '');
  const [password, setPassword] = useState('');
  const [errors, setErrors] = useState<{ email?: string; password?: string }>({});

  const passwordChanged = params.get('notice') === 'reset';

  function edited() {
    if (login.isError) login.reset();
    if (errors.email || errors.password) setErrors({});
  }

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const next = {
      email: validateEmail(email),
      password: validateExistingPassword(password),
    };
    setErrors(next);
    if (next.email || next.password) {
      const first = next.email ? 'email' : 'password';
      (event.currentTarget.elements.namedItem(first) as HTMLInputElement).focus();
      return;
    }
    // PublicOnly moves on once this succeeds.
    login.mutate({ email: email.trim(), password });
  }

  const failure = login.error instanceof AuthError ? login.error : null;

  return (
    <AuthLayout
      title="Welcome back"
      intro="Log in to run your company’s installs."
      onSubmit={submit}
      notice={
        failure ? (
          <Notice tone="danger" title={failure.message} announce />
        ) : passwordChanged ? (
          <Notice tone="success" title="Password changed. Log in with your new password." />
        ) : null
      }
      actions={
        <>
          <Button type="submit" variant="primary" block disabled={login.isPending}>
            {login.isPending ? 'Logging in…' : 'Log in'}
          </Button>
          {/* One way for both: log in can't say who is waiting to set up (QA-28). */}
          <Link
            className="t-label"
            to={email.trim() ? `/forgot?email=${encodeURIComponent(email.trim())}` : '/forgot'}
          >
            Forgot or never set a password?
          </Link>
        </>
      }
    >
      <TextField
        label="Work email"
        hideLabel
        icon="mail"
        placeholder="Work email"
        name="email"
        type="email"
        autoComplete="email"
        autoCapitalize="none"
        spellCheck={false}
        value={email}
        error={errors.email}
        onChange={(e) => {
          setEmail(e.target.value);
          edited();
        }}
      />
      <PasswordField
        label="Password"
        hideLabel
        icon="lock"
        placeholder="Password"
        name="password"
        autoComplete="current-password"
        maxLength={128}
        value={password}
        error={errors.password}
        onChange={(e) => {
          setPassword(e.target.value);
          edited();
        }}
      />
    </AuthLayout>
  );
}
