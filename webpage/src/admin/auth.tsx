import { useRef, useState, type ClipboardEvent, type KeyboardEvent } from 'react';
import { Navigate, useNavigate } from 'react-router-dom';
import { useAdmin } from '../state/admin';
import { useFeedback } from '../state/feedback';
import { AuthLayout } from '../seller/AuthLayout';
import { Field } from '../seller/ui';

type Step = 'login' | 'forgot' | 'check' | 'reset' | 'twofa';

/** Demo code accepted on the two-step page (same as the buyer sign up). */
const MOCK_CODE = '123456';

const COPY = {
  badge: 'Admin console',
  tagline: ['Run every market,', 'order and delivery.'],
  sub: 'Manage markets, goods, orders, riders, chefs and payments across every city from one place.',
  art: '/img/admin-hero.webp',
};

/** The admin sign in pages, one component per step. */
export function AdminAuth({ step }: { step: Step }) {
  switch (step) {
    case 'login':
      return <Login />;
    case 'forgot':
      return <Forgot />;
    case 'check':
      return <CheckEmail />;
    case 'reset':
      return <Reset />;
    case 'twofa':
      return <TwoStep />;
  }
}

function Login() {
  const navigate = useNavigate();
  const admin = useAdmin();
  const { toast } = useFeedback();
  const [email, setEmail] = useState(admin.email);
  const [password, setPassword] = useState('');
  const [keep, setKeep] = useState(true);

  const submit = () => {
    if (!email.includes('@')) return toast('Enter a valid email address', 'error');
    if (!password) return toast('Enter your password', 'error');
    admin.passwordAccepted(email.trim());
    navigate('/admin/2fa');
  };

  return (
    <AuthLayout
      {...COPY}
      title="Sign in"
      subtitle="Use your admin account to continue."
      footer={
        <span className="muted" style={{ fontSize: 12 }}>
          Access is by invitation.{' '}
          <a href="mailto:admin@gofeira.ng?subject=Admin%20access%20request">Request access</a>
        </span>
      }
    >
      <Field label="Email" type="email" value={email} onChange={setEmail} placeholder="you@gofeira.ng" />
      <Field label="Password" type="password" value={password} onChange={setPassword} />
      <div className="keep-row">
        <label className="check" style={{ padding: 0 }}>
          <input type="checkbox" checked={keep} onChange={(e) => setKeep(e.target.checked)} />
          Keep me signed in
        </label>
        <button className="btn link" onClick={() => navigate('/admin/forgot')}>
          Forgot password?
        </button>
      </div>
      <button className="btn block big" onClick={submit}>
        Sign in
      </button>
    </AuthLayout>
  );
}

function Forgot() {
  const navigate = useNavigate();
  const admin = useAdmin();
  const [email, setEmail] = useState(admin.email);

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate('/admin/login')}
      title="Forgot your password?"
      subtitle="Enter your admin email and we’ll send you a link to reset it."
      footer={
        <button className="btn link" onClick={() => navigate('/admin/login')}>
          Back to sign in
        </button>
      }
    >
      <Field label="Email" type="email" value={email} onChange={setEmail} placeholder="you@gofeira.ng" />
      <button
        className="btn block big"
        disabled={!email.includes('@')}
        onClick={() => {
          admin.setEmail(email.trim());
          navigate('/admin/check-email');
        }}
      >
        Send reset link
      </button>
    </AuthLayout>
  );
}

function CheckEmail() {
  const navigate = useNavigate();
  const { email } = useAdmin();
  const { toast } = useFeedback();

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate('/admin/forgot')}
      title="Check your email"
      subtitle={`If an admin account exists for ${email || 'that address'}, a reset link is on its way. It expires in 30 minutes.`}
      footer={
        <button className="btn link" onClick={() => navigate('/admin/login')}>
          Back to sign in
        </button>
      }
    >
      <div className="check-badge" aria-hidden>
        ✓
      </div>
      {/* Frontend only: stands in for the link in the email. */}
      <button className="btn block big" onClick={() => navigate('/admin/reset')}>
        Open email app
      </button>
      <div style={{ height: 10 }} />
      <button className="btn block big outlined" onClick={() => toast('A new link is on its way')}>
        Resend link
      </button>
    </AuthLayout>
  );
}

/** 0 to 4: length, upper and lower case, a number, a symbol. */
function strength(p: string): number {
  let s = 0;
  if (p.length >= 8) s++;
  if (/[a-z]/.test(p) && /[A-Z]/.test(p)) s++;
  if (/\d/.test(p)) s++;
  if (/[^A-Za-z0-9]/.test(p)) s++;
  return s;
}

const LEVELS = ['Too short', 'Weak', 'Fair', 'Good', 'Strong'];

function Reset() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const score = password ? strength(password) : 0;
  const long = password.length >= 8;
  const matches = long && password === confirm;

  return (
    <AuthLayout
      {...COPY}
      title="Set a new password"
      subtitle="Choose a password you haven’t used on Gofeira before."
    >
      <Field label="New password" type="password" value={password} onChange={setPassword} />
      {password && (
        <div className="meter" data-level={score}>
          <div className="segs">
            {[1, 2, 3, 4].map((n) => (
              <i key={n} className={n <= score ? 'on' : ''} />
            ))}
          </div>
          <span>{long ? LEVELS[score] : LEVELS[0]}</span>
        </div>
      )}
      <Field label="Confirm password" type="password" value={confirm} onChange={setConfirm} />
      <p className="hint-line" style={confirm && !matches ? { color: 'var(--error)' } : undefined}>
        {confirm && long && password !== confirm
          ? 'Passwords don’t match.'
          : 'At least 8 characters. Mix letters, numbers and symbols for a stronger password.'}
      </p>
      <button
        className="btn block big"
        disabled={!matches}
        onClick={() => {
          toast('Password updated. Sign in with your new password.', 'success');
          navigate('/admin/login', { replace: true });
        }}
      >
        Update password
      </button>
    </AuthLayout>
  );
}

function TwoStep() {
  const navigate = useNavigate();
  const admin = useAdmin();
  const { toast } = useFeedback();
  const [code, setCode] = useState('');
  const [backup, setBackup] = useState(false);

  // Skipping the password page would skip the first factor.
  if (!admin.pending) return <Navigate to="/admin/login" replace />;

  const submit = () => {
    if (code !== MOCK_CODE) {
      toast('Incorrect code. Try again.', 'error');
      return;
    }
    admin.finishSignIn();
    navigate('/admin/dashboard', { replace: true });
  };

  return (
    <AuthLayout
      {...COPY}
      onBack={() => {
        admin.signOut();
        navigate('/admin/login');
      }}
      title="Two-step verification"
      subtitle={
        backup
          ? 'Enter one of your 6-digit backup codes.'
          : 'Enter the 6-digit code from your authenticator app.'
      }
      footer={
        <button
          className="btn link"
          onClick={() => {
            setBackup((b) => !b);
            setCode('');
          }}
        >
          {backup ? 'Use authenticator app' : 'Use a backup code'}
        </button>
      }
    >
      <OtpInput value={code} onChange={setCode} />
      <button className="btn block big" disabled={code.length !== 6} onClick={submit}>
        Verify
      </button>
    </AuthLayout>
  );
}

/** Six single-digit boxes: auto-advance, backspace goes back, paste fills all. */
function OtpInput({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  const refs = useRef<(HTMLInputElement | null)[]>([]);
  const digits = Array.from({ length: 6 }, (_, i) => value[i] ?? '');

  const focus = (i: number) => refs.current[Math.max(0, Math.min(5, i))]?.focus();

  const set = (i: number, d: string) => {
    const next = digits.slice();
    next[i] = d;
    onChange(next.join('').slice(0, 6));
  };

  const onKey = (i: number, e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !digits[i]) {
      focus(i - 1);
    } else if (e.key === 'ArrowLeft') {
      focus(i - 1);
    } else if (e.key === 'ArrowRight') {
      focus(i + 1);
    }
  };

  const onPaste = (e: ClipboardEvent<HTMLInputElement>) => {
    const text = e.clipboardData.getData('text').replace(/\D/g, '').slice(0, 6);
    if (!text) return;
    e.preventDefault();
    onChange(text);
    focus(text.length);
  };

  return (
    <div className="otp" role="group" aria-label="Verification code">
      {digits.map((d, i) => (
        <input
          key={i}
          ref={(el) => {
            refs.current[i] = el;
          }}
          value={d}
          inputMode="numeric"
          autoComplete={i === 0 ? 'one-time-code' : 'off'}
          maxLength={1}
          autoFocus={i === 0}
          aria-label={`Digit ${i + 1}`}
          onChange={(e) => {
            const v = e.target.value.replace(/\D/g, '').slice(-1);
            set(i, v);
            if (v) focus(i + 1);
          }}
          onKeyDown={(e) => onKey(i, e)}
          onPaste={onPaste}
          onFocus={(e) => e.target.select()}
        />
      ))}
    </div>
  );
}
