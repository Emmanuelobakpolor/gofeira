import { type ReactNode } from 'react';

export const TOTAL_STEPS = 5;

export function Wordmark({ onLight }: { onLight?: boolean }) {
  return (
    <div className={`wordmark ${onLight ? 'light' : ''}`}>
      <img src="/img/logo-icon.png" height={24} alt="" />
      <img src="/img/logo-wordmark.png" height={22} alt="Gofeira" />
    </div>
  );
}

/**
 * Split layout used by the Buyer/Seller choice and seller onboarding: dark
 * brand panel on the left, form on the right. The panel is hidden on narrow
 * screens.
 */
export function AuthLayout({
  title,
  subtitle,
  children,
  footer,
  step,
  onBack,
  tagline = ['Good food.', 'Better business.'],
  sub = 'Sell fresh produce from your market stall to buyers across Lagos.',
  badge,
  art = '/img/seller-hero.webp',
}: {
  title: string;
  subtitle: string;
  children: ReactNode;
  footer?: ReactNode;
  step?: number;
  onBack?: () => void;
  /** Two lines shown large on the brand panel. */
  tagline?: string[];
  sub?: string;
  /** Small label under the logo on the brand panel, e.g. "Admin console". */
  badge?: string;
  /** Illustration that sits on the panel with no frame. */
  art?: string;
}) {
  return (
    <div className="auth">
      <aside className="brand-panel art">
        <Wordmark onLight />
        {badge && <div className="badge-label">{badge}</div>}
        <div className="tagline">
          {tagline[0]}
          <br />
          {tagline[1]}
        </div>
        <p className="sub">{sub}</p>
        <img className="art-img" src={art} alt="" />
        <small className="art-copy">© Gofeira</small>
      </aside>
      <main className="auth-main">
        <div className="auth-box">
          <div className="mobile-logo">
            <Wordmark />
          </div>
          {onBack && (
            <button className="back" onClick={onBack}>
              ← Back
            </button>
          )}
          {step != null && (
            <div className="steps">
              <div className="label">
                Step {step} of {TOTAL_STEPS}
              </div>
              <div className="bar">
                <i style={{ width: `${(step / TOTAL_STEPS) * 100}%` }} />
              </div>
            </div>
          )}
          <h1>{title}</h1>
          <p className="lead">{subtitle}</p>
          {children}
          {footer && <div style={{ marginTop: 18, textAlign: 'center' }}>{footer}</div>}
        </div>
      </main>
    </div>
  );
}
