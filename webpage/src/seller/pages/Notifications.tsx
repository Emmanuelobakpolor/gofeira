import { useState } from 'react';
import { useFeedback } from '../../state/feedback';
import { Btn, Filters, PageHeader, Panel, ToggleRow, Two } from '../ui';

interface Note {
  kind: 'Orders' | 'Payouts' | 'System';
  title: string;
  body: string;
  time: string;
  unread: boolean;
}

const SEED: Note[] = [
  { kind: 'Orders', title: 'New order #GF-20481', body: 'Tade Bakare ordered 2 crates of tomatoes.', time: '9 min ago', unread: true },
  { kind: 'Orders', title: 'New order #GF-20480', body: 'Chinedu Okoro ordered 20 kg onions.', time: '22 min ago', unread: true },
  { kind: 'Payouts', title: 'Payout sent', body: '₦318,000 is on its way to your bank.', time: 'Fri', unread: true },
  { kind: 'System', title: 'Low stock', body: 'Fresh tomatoes: 4 crates left.', time: 'Thu', unread: false },
  { kind: 'System', title: 'Stall verified', body: 'Your stall is now a verified Gofeira stall.', time: 'Mon', unread: false },
];

const FILTERS = ['All', 'Orders', 'Payouts', 'System'];

const PREFS = ['New order alerts', 'Payout updates', 'Low stock warnings', 'Reviews', 'Product tips'];

/** "Notifications & settings": a feed on one side, preferences on the other. */
export default function Notifications() {
  const { toast } = useFeedback();
  const [filter, setFilter] = useState('All');
  const [notes, setNotes] = useState(SEED);
  const [prefs, setPrefs] = useState<Record<string, boolean>>({
    'New order alerts': true,
    'Payout updates': true,
    'Low stock warnings': true,
    Reviews: false,
    'Product tips': false,
  });
  const [sms, setSms] = useState(true);
  const [email, setEmail] = useState(true);

  const shown = notes.filter((n) => filter === 'All' || n.kind === filter);
  const unread = notes.filter((n) => n.unread).length;

  const markRead = (i?: number) =>
    setNotes((all) => all.map((n, j) => (i === undefined || i === j ? { ...n, unread: false } : n)));

  return (
    <>
      <PageHeader
        title="Notifications & settings"
        subtitle={unread === 0 ? 'You’re all caught up.' : `${unread} unread`}
        actions={
          <Btn outlined disabled={unread === 0} onClick={() => markRead()}>
            Mark all as read
          </Btn>
        }
      />
      <Two
        main={
          <Panel title="Your updates">
            <Filters options={FILTERS} value={filter} onChange={setFilter} />
            {shown.length === 0 && <div className="empty">Nothing here</div>}
            {shown.map((n) => {
              const i = notes.indexOf(n);
              return (
                <div key={i} className={`feed-item ${n.unread ? 'unread' : ''}`} onClick={() => markRead(i)}>
                  <span className="dot" />
                  <div>
                    <b>{n.title}</b>
                    <span>{n.body}</span>
                  </div>
                  <time>{n.time}</time>
                </div>
              );
            })}
          </Panel>
        }
        side={
          <>
            <Panel title="Alert preferences">
              {PREFS.map((p) => (
                <ToggleRow key={p} label={p} on={prefs[p]} onChange={(v) => setPrefs((x) => ({ ...x, [p]: v }))} />
              ))}
            </Panel>
            <Panel title="How we reach you">
              <ToggleRow label="SMS" on={sms} onChange={setSms} />
              <ToggleRow label="Email" on={email} onChange={setEmail} />
              <div style={{ marginTop: 10 }}>
                <Btn block onClick={() => toast('Settings saved', 'success')}>
                  Save settings
                </Btn>
              </div>
            </Panel>
          </>
        }
      />
    </>
  );
}
