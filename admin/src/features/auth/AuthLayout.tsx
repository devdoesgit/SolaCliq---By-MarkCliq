import type { FormEvent, ReactNode } from 'react';
import { Link } from 'react-router';
import icon from '../../assets/solacliq-icon.svg';
import wordmark from '../../assets/solacliq-wordmark-black.svg';
import { APP_NAME } from '../../config';

/** The brand on the left, the work on the right: every screen outside a company. */
export function AuthFrame({ children }: { children: ReactNode }) {
  return (
    <div className="auth">
      <aside className="auth-panel" aria-label={`About ${APP_NAME}`}>
        {/* On the sun's colour: the icon brings its own tile, the wordmark is one colour. */}
        <img className="auth-icon" src={icon} alt="" width={88} height={88} />
        <img className="auth-wordmark" src={wordmark} alt={APP_NAME} width={243} height={100} />
        <p className="auth-tagline">Every solar install, in one place.</p>
      </aside>
      <main className="auth-main">
        <div className="auth-work">{children}</div>
        <p className="auth-legal">
          <Link to="/terms">Terms of Use</Link> <Link to="/privacy">Privacy Policy</Link>
        </p>
      </main>
    </div>
  );
}

export interface AuthLayoutProps {
  title: string;
  intro?: string;
  /** An error or a success message from the last step. */
  notice?: ReactNode;
  onSubmit: (event: FormEvent<HTMLFormElement>) => void;
  /** The fields. */
  children: ReactNode;
  /** The submit button, then any secondary links. */
  actions: ReactNode;
}

/** The frame shared by the log in and reset pages. */
export function AuthLayout({ title, intro, notice, onSubmit, children, actions }: AuthLayoutProps) {
  return (
    <AuthFrame>
      <h1 className="auth-title">{title}</h1>
      {intro && <p className="auth-intro">{intro}</p>}
      {notice}
      <form className="auth-form" onSubmit={onSubmit} noValidate>
        <div className="auth-fields">{children}</div>
        <div className="auth-actions">{actions}</div>
      </form>
    </AuthFrame>
  );
}
