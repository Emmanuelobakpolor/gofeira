import { useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useAdmin } from '../../../state/admin';
import { useFeedback } from '../../../state/feedback';
import { PageHeader, Panel, Switch } from '../../../seller/ui';
import { ACTIVITY } from '../data';
import { Avatar, F, Modal, Table, Tabs, Tag } from '../ui';

const TABS = ['Profile', 'Security', 'Notifications', 'Activity'];

export default function Account() {
  const [params, setParams] = useSearchParams();
  const raw = params.get('tab') ?? 'Profile';
  const tab = TABS.includes(raw) ? raw : 'Profile';
  const navigate = useNavigate();

  return (
    <>
      <PageHeader
        title={{ Profile: 'My profile', Security: 'Security', Notifications: 'Notification preferences', Activity: 'Activity log' }[tab]!}
        subtitle={tab === 'Profile' ? 'Manage your personal details' : undefined}
        onBack={() => navigate(-1)}
      />
      <Tabs tabs={TABS} value={tab} onChange={(t) => setParams(t === 'Profile' ? {} : { tab: t })} />
      {tab === 'Profile' && <Profile />}
      {tab === 'Security' && <Security />}
      {tab === 'Notifications' && <Prefs />}
      {tab === 'Activity' && <Activity />}
    </>
  );
}

function Profile() {
  const admin = useAdmin();
  const { toast } = useFeedback();
  const [name, setName] = useState('Adaeze Okoye');
  const [phone, setPhone] = useState('0803 234 5678');
  const [lang, setLang] = useState('English');
  const [zone, setZone] = useState('Africa/Lagos');
  const [dirty, setDirty] = useState(false);
  const mark = <T,>(set: (v: T) => void) => (v: T) => {
    set(v);
    setDirty(true);
  };

  return (
    <div className="a-cols" style={{ gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))' }}>
      <div style={{ display: 'contents' }}>
        <Panel>
          <div className="a-profile">
            <Avatar name={name} size={84} />
            <b style={{ fontSize: 15, marginTop: 8 }}>{name}</b>
            <small className="muted">{admin.email || 'adaeze@gofeira.ng'}</small>
            <Tag>Admin</Tag>
            <button className="btn outlined sm" style={{ marginTop: 10 }} onClick={() => toast('Photo upload is not connected yet')}>
              Change photo
            </button>
            <small className="muted" style={{ marginTop: 10 }}>
              Joined Jan 2025 · Last sign in today, 09:41
            </small>
          </div>
        </Panel>
        <Panel title="Personal details">
          <div className="row2">
            <F label="Full name" value={name} onChange={mark(setName)} />
            <F label="Phone" value={phone} onChange={mark(setPhone)} />
          </div>
          <div className="row2">
            <F label="Email" value={admin.email || 'adaeze@gofeira.ng'} onChange={() => undefined} hint="Verified. Contact support to change it." />
            <F label="Role" value="Admin" onChange={() => undefined} />
          </div>
          <div className="row2">
            <F label="Language" value={lang} onChange={mark(setLang)} options={['English', 'Yoruba', 'Hausa', 'Igbo']} />
            <F label="Time zone" value={zone} onChange={mark(setZone)} options={['Africa/Lagos', 'UTC']} />
          </div>
          <div className="a-toolbar" style={{ justifyContent: 'flex-end', margin: 0 }}>
            <button className="btn outlined sm" disabled={!dirty} onClick={() => setDirty(false)}>
              Discard
            </button>
            <button
              className="btn sm"
              disabled={!dirty}
              onClick={() => {
                setDirty(false);
                toast('Profile saved', 'success');
              }}
            >
              Save changes
            </button>
          </div>
        </Panel>
      </div>
    </div>
  );
}

const SESSIONS = [
  { device: 'Chrome on Mac', where: 'Lagos, NG', last: 'Active now', current: true },
  { device: 'Safari on iPhone', where: 'Lagos, NG', last: '2 h ago', current: false },
  { device: 'Chrome on Windows', where: 'Abuja, NG', last: 'Yesterday', current: false },
];

function Security() {
  const { toast, confirm } = useFeedback();
  const [pw, setPw] = useState(false);
  const [sessions, setSessions] = useState(SESSIONS);
  const [cur, setCur] = useState('');
  const [next, setNext] = useState('');

  return (
    <div className="a-cols c11">
      <div className="a-stack">
        <Panel title="Password">
          <div className="a-toolbar" style={{ margin: 0 }}>
            <span className="muted">Last changed 3 months ago</span>
            <span className="grow" />
            <button className="btn outlined sm" onClick={() => setPw(true)}>
              Change
            </button>
          </div>
        </Panel>
        <Panel title="Two-step verification">
          <div className="a-toolbar" style={{ margin: '0 0 12px' }}>
            <span>Authenticator app</span>
            <Tag>On</Tag>
            <span className="grow" />
            <button className="btn outlined sm" onClick={() => toast('Manage your authenticator in the app')}>
              Manage
            </button>
          </div>
          <div className="a-toolbar" style={{ margin: 0 }}>
            <span>Backup codes</span>
            <span className="grow" />
            <button className="btn outlined sm" onClick={() => toast('New backup codes sent to your email', 'success')}>
              View
            </button>
          </div>
        </Panel>
      </div>
      <Panel
        title="Active sessions"
        action={sessions.length > 1 ? 'Sign out all others' : undefined}
        onAction={async () => {
          const ok = await confirm({ title: 'Sign out other sessions?', message: 'Every other device will be signed out.', confirmLabel: 'Sign out', icon: '⎋', danger: true });
          if (ok) setSessions((s) => s.filter((x) => x.current));
        }}
      >
        <Table
          rows={sessions}
          cols={[
            { h: 'Device', r: (s) => <b>{s.device}</b> },
            { h: 'Location', r: (s) => s.where },
            { h: 'Last active', r: (s) => s.last },
            {
              h: '',
              align: 'right',
              r: (s) =>
                s.current ? (
                  <Tag>This device</Tag>
                ) : (
                  <button className="btn link" style={{ padding: 0, color: 'var(--error)' }} onClick={() => setSessions((x) => x.filter((y) => y !== s))}>
                    Sign out
                  </button>
                ),
            },
          ]}
        />
      </Panel>
      {pw && (
        <Modal
          title="Change password"
          onClose={() => setPw(false)}
          actions={
            <>
              <button className="btn outlined sm" onClick={() => setPw(false)}>
                Cancel
              </button>
              <button
                className="btn sm"
                disabled={!cur || next.length < 8}
                onClick={() => {
                  setPw(false);
                  setCur('');
                  setNext('');
                  toast('Password updated', 'success');
                }}
              >
                Update password
              </button>
            </>
          }
        >
          <F label="Current password" type="password" value={cur} onChange={setCur} />
          <F label="New password" type="password" value={next} onChange={setNext} hint="At least 8 characters." />
        </Modal>
      )}
    </div>
  );
}

const EVENTS = ['New order', 'Delivery issue', 'Wholesale application', 'Dispute opened', 'Payout due', 'Low stock'];

function Prefs() {
  const { toast } = useFeedback();
  const [on, setOn] = useState<Record<string, boolean>>(() => {
    const m: Record<string, boolean> = {};
    EVENTS.forEach((e, i) => {
      m[`${e}|Email`] = true;
      m[`${e}|Push`] = i !== 5;
      m[`${e}|SMS`] = i === 1 || i === 3;
    });
    return m;
  });

  return (
    <Panel>
      <table className="a-matrix">
        <thead>
          <tr>
            <th>Event</th>
            <th>Email</th>
            <th>Push</th>
            <th>SMS</th>
          </tr>
        </thead>
        <tbody>
          {EVENTS.map((e) => (
            <tr key={e}>
              <td>{e}</td>
              {['Email', 'Push', 'SMS'].map((c) => {
                const k = `${e}|${c}`;
                return (
                  <td key={c}>
                    <Switch
                      on={on[k]}
                      label={`${e} by ${c}`}
                      onChange={(v) => {
                        setOn({ ...on, [k]: v });
                        toast('Preference saved');
                      }}
                    />
                  </td>
                );
              })}
            </tr>
          ))}
        </tbody>
      </table>
    </Panel>
  );
}

function Activity() {
  const { toast } = useFeedback();
  return (
    <>
      <div className="a-toolbar" style={{ justifyContent: 'flex-end' }}>
        <button className="btn outlined sm" onClick={() => toast('Activity log export started', 'success')}>
          Export
        </button>
      </div>
      <Panel>
        <Table
          rows={ACTIVITY}
          cols={[
            { h: 'When', r: (a) => a.when },
            { h: 'Activity', r: (a) => <b>{a.action}</b> },
            { h: 'Target', r: (a) => a.target },
            { h: 'Device', r: (a) => a.device },
          ]}
        />
      </Panel>
    </>
  );
}
