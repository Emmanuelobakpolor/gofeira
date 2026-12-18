import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useFeedback } from '../state/feedback';
import { useSeller } from '../state/seller';
import { ApiError, authApi, pending } from '../lib/api';
import { AuthLayout } from './AuthLayout';
import { Field, Note, SelectField } from './ui';

type Step = 'signup' | 'verify' | 'store' | 'payouts' | 'review' | 'login';

const MARKETS = ['Mile 12 Market', 'Balogun Market', 'Oyingbo Market', 'Ikeja Market', 'Ketu Market'];
const CATEGORIES = [
  'Tomatoes', 'Peppers', 'Onions', 'Yams', 'Rice & grains',
  'Beans', 'Palm oil', 'Leafy greens', 'Poultry & eggs', 'Spices',
];
const BANKS = ['Access Bank', 'GTBank', 'First Bank', 'UBA', 'Zenith Bank', 'Opay', 'Moniepoint'];

/** The seller onboarding and sign-in screens, one component per step. */
export function SellerAuth({ step }: { step: Step }) {
  switch (step) {
    case 'signup':
      return <Signup />;
    case 'verify':
      return <Verify />;
    case 'store':
      return <StoreStep />;
    case 'payouts':
      return <Payouts />;
    case 'review':
      return <Review />;
    case 'login':
      return <Login />;
  }
}

function Signup() {
  const navigate = useNavigate();
  const seller = useSeller();
  const [owner, setOwner] = useState('');
  const [business, setBusiness] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const { toast } = useFeedback();

  const valid =
    owner.trim() &&
    business.trim() &&
    email.includes('@') &&
    phone.trim().length >= 10 &&
    password.length >= 8 &&
    !busy;

  const submit = async () => {
    setBusy(true);
    try {
      await authApi.signup(owner.trim(), email.trim(), 'seller');
      // The password is set once the email is verified (next screen).
      pending.password = password;
      seller.register({
        ownerName: owner.trim(),
        businessName: business.trim(),
        email: email.trim(),
        phone: phone.trim(),
      });
      navigate('/seller/verify');
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthLayout
      step={1}
      onBack={() => navigate(-1)}
      title="Create your vendor account"
      subtitle="Tell us about you and your business."
      footer={
        <button className="btn link" onClick={() => navigate('/seller/login')}>
          Already have an account? Sign in
        </button>
      }
    >
      <Field label="Your full name" value={owner} onChange={setOwner} />
      <Field label="Business or stall name" value={business} onChange={setBusiness} />
      <Field label="Email address" type="email" value={email} onChange={setEmail} />
      <Field label="Phone number" type="tel" prefix="+234" value={phone} onChange={setPhone} />
      <Field
        label="Password"
        type="password"
        value={password}
        onChange={setPassword}
        placeholder="At least 8 characters"
      />
      <button
        className="btn block big"
        disabled={!valid}
        onClick={submit}
      >
        Continue
      </button>
    </AuthLayout>
  );
}

function Verify() {
  const navigate = useNavigate();
  const { profile } = useSeller();
  const { toast } = useFeedback();
  const [code, setCode] = useState('');
  const [busy, setBusy] = useState(false);

  const submit = async () => {
    setBusy(true);
    try {
      const token = await authApi.verify(profile.email, 'signup', code.trim());
      await authApi.setPassword(token, pending.password);
      pending.password = '';
      navigate('/seller/store');
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  const resend = async () => {
    try {
      await authApi.resend(profile.email, 'signup');
      toast('A new code is on its way');
    } catch (e) {
      toast(errText(e), 'error');
    }
  };

  return (
    <AuthLayout
      step={2}
      onBack={() => navigate(-1)}
      title="Verify your email"
      subtitle={`We sent a 6-digit code to ${profile.email || 'your email'}.`}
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
      <button className="btn block big" disabled={code.trim().length !== 6 || busy} onClick={submit}>
        Verify
      </button>
    </AuthLayout>
  );
}

function StoreStep() {
  const navigate = useNavigate();
  const seller = useSeller();
  const [market, setMarket] = useState('');
  const [picked, setPicked] = useState<string[]>([]);

  const toggle = (c: string) =>
    setPicked((p) => (p.includes(c) ? p.filter((x) => x !== c) : [...p, c]));

  return (
    <AuthLayout
      step={3}
      onBack={() => navigate(-1)}
      title="What’s in your stall?"
      subtitle="Pick your market and what you sell. You can add more later."
    >
      <SelectField
        label="Your market"
        value={market}
        onChange={setMarket}
        options={MARKETS}
        placeholder="Select a market"
      />
      <div className="field">
        <label>What you sell</label>
        <div className="chips">
          {CATEGORIES.map((c) => (
            <button
              key={c}
              className={`chip ${picked.includes(c) ? 'on' : ''}`}
              onClick={() => toggle(c)}
            >
              {c}
            </button>
          ))}
        </div>
      </div>
      <button
        className="btn block big"
        disabled={!market || picked.length === 0}
        onClick={() => {
          seller.saveStore(market, picked);
          navigate('/seller/payouts');
        }}
      >
        Continue
      </button>
    </AuthLayout>
  );
}

function Payouts() {
  const navigate = useNavigate();
  const seller = useSeller();
  const [uploaded, setUploaded] = useState(false);
  const [bank, setBank] = useState('');
  const [account, setAccount] = useState('');

  const ready = uploaded && bank && account.length === 10;

  return (
    <AuthLayout
      step={4}
      onBack={() => navigate(-1)}
      title="Verify your stall, set up payouts"
      subtitle="We pay your earnings straight to your bank account."
    >
      <button className={`upload ${uploaded ? 'done' : ''}`} onClick={() => setUploaded((u) => !u)}>
        <span>{uploaded ? '✓' : '⬆'}</span>
        {uploaded ? 'ID and stall photo added' : 'Upload ID and a photo of your stall'}
      </button>
      <SelectField
        label="Bank"
        value={bank}
        onChange={setBank}
        options={BANKS}
        placeholder="Select your bank"
      />
      <Field
        label="Account number"
        value={account}
        onChange={(v) => setAccount(v.replace(/\D/g, '').slice(0, 10))}
        placeholder="10 digits"
      />
      <Note>Payouts are sent every Friday for completed orders.</Note>
      <div style={{ height: 20 }} />
      <button
        className="btn block big"
        disabled={!ready}
        onClick={() => {
          seller.submitForReview(bank, account);
          navigate('/seller/review', { replace: true });
        }}
      >
        Submit for review
      </button>
    </AuthLayout>
  );
}

function Review() {
  const navigate = useNavigate();
  const seller = useSeller();
  const approved = seller.status === 'approved';

  return (
    <AuthLayout
      title={approved ? `You’re approved, ${seller.firstName}` : 'Your application is under review'}
      subtitle={
        approved
          ? `${seller.profile.businessName || 'Your stall'} is ready to start selling.`
          : `We usually verify new stalls within 24 hours. We’ll email ${
              seller.profile.email || 'you'
            } when you’re cleared.`
      }
    >
      <Note amber={!approved} title={approved ? 'All set' : 'What we’re checking'}>
        {approved
          ? 'Open your dashboard to add products and take orders.'
          : `Your ID, your stall at ${seller.profile.market || 'your market'} and your payout account.`}
      </Note>
      <div style={{ height: 20 }} />
      {approved ? (
        <button className="btn block big" onClick={() => navigate('/seller/dashboard', { replace: true })}>
          Go to dashboard
        </button>
      ) : (
        <button className="btn block big" onClick={seller.checkStatus}>
          Check status
        </button>
      )}
    </AuthLayout>
  );
}

function Login() {
  const navigate = useNavigate();
  const seller = useSeller();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const { toast } = useFeedback();

  const submit = async () => {
    setBusy(true);
    try {
      const { user } = await authApi.login(email.trim(), password);
      if (user.role !== 'seller') {
        toast('This account is not a seller account.', 'error');
        return;
      }
      // Frontend only beyond sign in: any seller lands on the demo store,
      // unless an application is already in progress.
      const inProgress = seller.profile.ownerName !== '' && seller.status !== 'approved';
      seller.signIn({ name: user.full_name, email: user.email });
      navigate(inProgress ? '/seller/review' : '/seller/dashboard', { replace: true });
    } catch (e) {
      toast(errText(e), 'error');
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthLayout
      onBack={() => navigate(-1)}
      title="Welcome back to your stall"
      subtitle="Sign in to manage your orders and products."
    >
      <Field label="Email address" type="email" value={email} onChange={setEmail} />
      <Field label="Password" type="password" value={password} onChange={setPassword} />
      <button
        className="btn block big"
        disabled={!email.includes('@') || !password || busy}
        onClick={submit}
      >
        Sign in
      </button>
    </AuthLayout>
  );
}

const errText = (e: unknown) => (e instanceof ApiError ? e.message : 'Something went wrong.');
