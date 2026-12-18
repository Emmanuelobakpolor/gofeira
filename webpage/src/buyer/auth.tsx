import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useFeedback } from '../state/feedback';
import { useBuyer } from '../state/buyer';
import { ApiError, authApi, pending } from '../lib/api';
import { AuthLayout } from '../seller/AuthLayout';
import { Field } from '../seller/ui';

type Step = 'signup' | 'verify' | 'password' | 'login' | 'forgot';

const COPY = {
  tagline: ['Fresh from the market,', 'to your doorstep.'],
  sub: 'Shop tomatoes, peppers, rice, yam and more from trusted local sellers.',
  art: '/img/buyer-hero.webp',
};

/** The buyer sign up and sign in pages, one component per step. */
export function BuyerAuth({ step }: { step: Step }) {
  switch (step) {
    case 'signup':
      return <Signup />;
    case 'verify':
      return <Verify />;
    case 'password':
      return <CreatePassword />;
    case 'login':
      return <Login />;
    case 'forgot':
      return <Forgot />;
  }
}

function Signup() {
  const navigate = useNavigate();
  const buyer = useBuyer();
  const [name, setName] = useState('');
  const { toast } = useFeedback();
  const [email, setEmail] = useState('');
  const [busy, setBusy] = useState(false);
  const valid = name.trim() && email.includes('@') && !busy;

  const submit = async () => {
    setBusy(true);
    try {
      await authApi.signup(name.trim(), email.trim(), 'buyer');
      buyer.startSignup(name.trim(), email.trim());
      navigate('/buyer/verify');
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate('/start')}
      title="Create your account"
      subtitle="Sign up to order fresh food from local markets."
      footer={
        <button className="btn link" onClick={() => navigate('/buyer/login')}>
          Already have an account? Sign in
        </button>
      }
    >
      <Field label="Full name" value={name} onChange={setName} />
      <Field label="Email" type="email" value={email} onChange={setEmail} />
      <button
        className="btn block big"
        disabled={!valid}
        onClick={submit}
      >
        Verify email
      </button>
    </AuthLayout>
  );
}

function Verify() {
  const navigate = useNavigate();
  const { email } = useBuyer();
  const { toast } = useFeedback();
  const [code, setCode] = useState('');
  const [busy, setBusy] = useState(false);

  const submit = async () => {
    setBusy(true);
    try {
      pending.token = await authApi.verify(email, 'signup', code);
      navigate('/buyer/password');
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  const resend = async () => {
    try {
      await authApi.resend(email, 'signup');
      toast('A new code is on its way');
    } catch (e) {
      toast(errText(e), 'error');
    }
  };

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate(-1)}
      title="Enter the code"
      subtitle={`Type in the 6-digit code sent to ${email || 'your email'}.`}
      footer={
        <button className="btn link" onClick={resend}>
          Resend code
        </button>
      }
    >
      <Field
        label="Verification code"
        value={code}
        onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
        placeholder="123456"
      />
      <button className="btn block big" disabled={code.length !== 6 || busy} onClick={submit}>
        Verify
      </button>
    </AuthLayout>
  );
}

function CreatePassword() {
  const navigate = useNavigate();
  const buyer = useBuyer();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [busy, setBusy] = useState(false);
  const { toast } = useFeedback();
  const matches = password.length >= 8 && password === confirm;

  const submit = async () => {
    setBusy(true);
    try {
      const session = await authApi.setPassword(pending.token, password);
      pending.token = '';
      buyer.signIn(session.user.email);
      navigate('/buyer', { replace: true });
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate(-1)}
      title="You will need a password"
      subtitle="Create an 8-character long password to secure your account."
    >
      <Field label="Password" type="password" value={password} onChange={setPassword} />
      <Field label="Confirm password" type="password" value={confirm} onChange={setConfirm} />
      {confirm && !matches && (
        <p style={{ color: 'var(--error)', fontSize: 12, margin: '-6px 0 14px' }}>
          {password.length < 8 ? 'Use at least 8 characters.' : 'Passwords don’t match.'}
        </p>
      )}
      <button
        className="btn block big"
        disabled={!matches || busy}
        onClick={submit}
      >
        Create account
      </button>
    </AuthLayout>
  );
}

function Login() {
  const navigate = useNavigate();
  const buyer = useBuyer();
  const { toast } = useFeedback();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');

  const [busy, setBusy] = useState(false);

  const submit = async () => {
    if (!email.includes('@')) return toast('Enter a valid email address', 'error');
    if (!password) return toast('Enter your password', 'error');
    setBusy(true);
    try {
      const session = await authApi.login(email.trim(), password);
      buyer.signIn(session.user.email);
      navigate('/buyer', { replace: true });
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate('/start')}
      title="Welcome back"
      subtitle="Sign in to keep ordering fresh food."
      footer={
        <button className="btn link" onClick={() => navigate('/buyer/signup')}>
          Don’t have an account? Sign up
        </button>
      }
    >
      <Field label="Email" type="email" value={email} onChange={setEmail} />
      <Field label="Password" type="password" value={password} onChange={setPassword} />
      <div style={{ textAlign: 'right', margin: '-4px 0 16px' }}>
        <button
          className="btn link"
          style={{ padding: 0, color: 'var(--text-2)', fontWeight: 500, fontSize: 13 }}
          onClick={() => navigate('/buyer/forgot')}
        >
          Forgot password
        </button>
      </div>
      <button className="btn block big" disabled={busy} onClick={submit}>
        Log in
      </button>
    </AuthLayout>
  );
}

function Forgot() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [stage, setStage] = useState<'email' | 'code' | 'password'>('email');
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [token, setToken] = useState('');
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [busy, setBusy] = useState(false);

  const run = async (fn: () => Promise<void>) => {
    setBusy(true);
    try {
      await fn();
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  const sendCode = () =>
    run(async () => {
      await authApi.forgot(email.trim());
      setStage('code');
    });
  const checkCode = () =>
    run(async () => {
      setToken(await authApi.verify(email.trim(), 'reset', code));
      setStage('password');
    });
  const savePassword = () =>
    run(async () => {
      await authApi.reset(token, password);
      toast('Password updated. Sign in with your new password.');
      navigate('/buyer/login', { replace: true });
    });

  const matches = password.length >= 8 && password === confirm;

  return (
    <AuthLayout
      {...COPY}
      onBack={() => navigate('/buyer/login')}
      title={stage === 'password' ? 'Choose a new password' : 'Forgot password?'}
      subtitle={
        stage === 'email'
          ? 'Enter your email and we’ll send you a 6-digit code.'
          : stage === 'code'
            ? `Type in the code sent to ${email}.`
            : 'Use at least 8 characters.'
      }
      footer={
        stage === 'code' ? (
          <button
            className="btn link"
            onClick={() =>
              run(async () => {
                await authApi.resend(email.trim(), 'reset');
                toast('A new code is on its way');
              })
            }
          >
            Resend code
          </button>
        ) : undefined
      }
    >
      {stage === 'email' && (
        <>
          <Field label="Email" type="email" value={email} onChange={setEmail} />
          <button className="btn block big" disabled={!email.includes('@') || busy} onClick={sendCode}>
            Send code
          </button>
        </>
      )}
      {stage === 'code' && (
        <>
          <Field
            label="Verification code"
            value={code}
            onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
            placeholder="123456"
          />
          <button className="btn block big" disabled={code.length !== 6 || busy} onClick={checkCode}>
            Verify
          </button>
        </>
      )}
      {stage === 'password' && (
        <>
          <Field label="New password" type="password" value={password} onChange={setPassword} />
          <Field label="Confirm password" type="password" value={confirm} onChange={setConfirm} />
          {confirm && !matches && (
            <p style={{ color: 'var(--error)', fontSize: 12, margin: '-6px 0 14px' }}>
              {password.length < 8 ? 'Use at least 8 characters.' : 'Passwords don’t match.'}
            </p>
          )}
          <button className="btn block big" disabled={!matches || busy} onClick={savePassword}>
            Update password
          </button>
        </>
      )}
    </AuthLayout>
  );
}

const errText = (e: unknown) => (e instanceof ApiError ? e.message : 'Something went wrong.');
