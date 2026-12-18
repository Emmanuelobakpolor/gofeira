import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../../lib/format';
import { useFeedback } from '../../../state/feedback';
import { KV, PageHeader, Panel, Switch, ToggleRow } from '../../../seller/ui';
import { BANNERS, DISPUTES, PROMOS, REVIEWS, THREADS } from '../data';
import { Avatar, Choice, Drawer, F, Facts, Status, Table, Tabs, Tag } from '../ui';

/* ---------------- Disputes ---------------- */

export function Disputes() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [tab, setTab] = useState('Open 3');
  const rows = DISPUTES.filter((d) => {
    if (tab.startsWith('Open')) return d.status === 'Open';
    if (tab.startsWith('Investigating')) return d.status === 'Investigating';
    return d.status === 'Resolved';
  });
  return (
    <>
      <PageHeader
        title="Disputes & refunds"
        subtitle="Cases"
        actions={
          <button className="btn outlined sm" onClick={() => toast('Disputes export started', 'success')}>
            Export
          </button>
        }
      />
      <Tabs tabs={['Open 3', 'Investigating 1', 'Resolved 12']} value={tab} onChange={setTab} />
      <Panel>
        <Table
          rows={rows}
          empty="No cases here."
          onRow={(d) => navigate(`/admin/disputes/${d.id}`)}
          cols={[
            { h: 'Case', r: (d) => <span className="link-cell">#{d.id}</span> },
            { h: 'Order', r: (d) => `#${d.order}` },
            { h: 'Customer', r: (d) => d.customer },
            { h: 'Reason', r: (d) => d.reason },
            { h: 'Amount', r: (d) => naira(d.amount) },
            { h: 'Opened', r: (d) => d.opened },
            { h: 'Owner', r: (d) => d.owner },
            { h: 'Status', r: (d) => <Status>{d.status}</Status> },
          ]}
        />
      </Panel>
    </>
  );
}

export function DisputeDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const d = DISPUTES.find((x) => x.id === id) ?? DISPUTES[0];
  const [resolution, setResolution] = useState('refund');
  const [reply, setReply] = useState('');
  const [msgs, setMsgs] = useState<[string, string][]>([
    ['them', `The ${d.reason.toLowerCase()} on my order. Please help.`],
    ['me', 'Sorry about that. We’re looking into it with the seller.'],
  ]);
  const [done, setDone] = useState(d.status === 'Resolved');

  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/disputes')}
        title={`Case #${d.id}`}
        subtitle={`${d.reason} · opened ${d.opened.toLowerCase()}`}
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Assigned to you', 'success')}>
              Assign to me
            </button>
            <button
              className="btn sm"
              disabled={done}
              onClick={() => {
                setDone(true);
                toast('Case resolved', 'success');
              }}
            >
              Resolve case
            </button>
          </>
        }
      />
      <div style={{ marginBottom: 14 }}>
        <Status>{done ? 'Resolved' : d.status}</Status>
      </div>
      <div className="a-cols c21">
        <Panel title="Conversation">
          <div className="a-chat">
            {msgs.map(([who, text], i) => (
              <div key={i} className={who === 'me' ? 'me' : ''}>
                <small>{who === 'me' ? 'You' : d.customer}</small>
                {text}
              </div>
            ))}
          </div>
          <h4 style={{ fontSize: 11, color: 'var(--hint)', margin: '12px 0 6px' }}>EVIDENCE</h4>
          <div className="a-toolbar">
            <span className="a-thumb" style={{ width: 64, height: 64 }}>📷</span>
            <span className="a-thumb" style={{ width: 64, height: 64 }}>📷</span>
          </div>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              if (!reply.trim()) return;
              setMsgs([...msgs, ['me', reply.trim()]]);
              setReply('');
            }}
          >
            <F label="Reply" value={reply} onChange={setReply} rows={2} placeholder="Write a reply…" />
            <button className="btn sm" disabled={!reply.trim()}>
              Send
            </button>
          </form>
        </Panel>
        <div className="a-stack">
          <Panel title="Order">
            <KV label="Order" value={`#${d.order}`} />
            <KV label="Customer" value={d.customer} />
            <KV label="Total" value={naira(d.amount * 5)} />
            <KV label="Disputed" value={naira(d.amount)} />
          </Panel>
          <Panel title="Resolution">
            <Choice
              value={resolution}
              onChange={setResolution}
              options={[
                { value: 'refund', label: 'Refund missing item', right: naira(d.amount) },
                { value: 'credit', label: 'Credit to wallet' },
                { value: 'reject', label: 'Reject case' },
              ]}
            />
          </Panel>
        </div>
      </div>
    </>
  );
}

/* ---------------- Reviews ---------------- */

export function Reviews() {
  const { toast } = useFeedback();
  const [tab, setTab] = useState('All');
  const [rows, setRows] = useState(REVIEWS);
  const shown = rows.filter((r) => tab === 'All' || (tab === 'Meals' && /rice|yam/i.test(r.item)) || (tab === 'Goods' && !/rice|yam/i.test(r.item)) || (tab === 'Flagged' && r.status === 'Flagged'));
  return (
    <>
      <PageHeader
        title="Reviews"
        subtitle="Read and moderate customer reviews"
        actions={<button className="btn outlined sm" onClick={() => toast('Reviews export started', 'success')}>Export</button>}
      />
      <Tabs tabs={['All', 'Meals', 'Goods', 'Flagged']} value={tab} onChange={setTab} />
      <Panel>
        <Table
          rows={shown}
          empty="No reviews here."
          cols={[
            { h: 'Customer', r: (r) => <b>{r.customer}</b> },
            { h: 'Item', r: (r) => r.item },
            { h: 'Rating', r: (r) => <span style={{ color: 'var(--brand-orange)' }}>{'★'.repeat(r.rating)}{'☆'.repeat(5 - r.rating)}</span> },
            { h: 'Review', r: (r) => <span className="wrap" style={{ whiteSpace: 'normal' }}>{r.text}</span> },
            { h: 'Date', r: (r) => r.date },
            { h: 'Status', r: (r) => <Status>{r.status}</Status> },
            {
              h: '',
              align: 'right',
              r: (r) =>
                r.status === 'Flagged' ? (
                  <button className="btn outlined sm" onClick={() => { setRows(rows.map((x) => (x === r ? { ...x, status: 'Published' } : x))); toast('Review published'); }}>
                    Publish
                  </button>
                ) : (
                  <button className="btn link" style={{ padding: 0 }} onClick={() => toast('Reply sent', 'success')}>
                    Reply
                  </button>
                ),
            },
          ]}
        />
      </Panel>
    </>
  );
}

/* ---------------- Promotions ---------------- */

export function Promotions() {
  const { toast } = useFeedback();
  const [adding, setAdding] = useState(false);
  const [title, setTitle] = useState('');
  const [msg, setMsg] = useState('');
  const [audience, setAudience] = useState('All users');
  const [when, setWhen] = useState('Now');
  return (
    <>
      <PageHeader
        title="Promotions"
        subtitle="Codes and push notifications"
        actions={
          <button className="btn sm" onClick={() => setAdding(true)}>
            + Create code
          </button>
        }
      />
      <div className="a-cols c32">
        <Panel title="Promo codes">
          <Table
            rows={PROMOS}
            cols={[
              { h: 'Code', r: (p) => <b>{p.code}</b> },
              { h: 'Discount', r: (p) => p.discount },
              { h: 'Applies to', r: (p) => p.applies },
              { h: 'Uses', r: (p) => p.uses },
              { h: 'Ends', r: (p) => p.ends },
              { h: 'Status', r: (p) => <Status>{p.status}</Status> },
            ]}
          />
        </Panel>
        <Panel title="Send a notification">
          <F label="Title" value={title} onChange={setTitle} placeholder="Fresh deals today" />
          <F label="Message" value={msg} onChange={setMsg} rows={3} placeholder="Free delivery on orders above ₦10,000" />
          <div className="row2">
            <F label="Audience" value={audience} onChange={setAudience} options={['All users', 'Retail', 'Wholesale', 'Inactive 30 days']} />
            <F label="When" value={when} onChange={setWhen} options={['Now', 'Tomorrow 9 AM', 'Friday 5 PM']} />
          </div>
          <div className="a-toolbar" style={{ margin: 0 }}>
            <button className="btn outlined sm" disabled={!title.trim() || !msg.trim()} onClick={() => toast(when === 'Now' ? 'Sending…' : `Scheduled for ${when}`, 'success')}>
              Schedule
            </button>
            <button
              className="btn sm"
              disabled={!title.trim() || !msg.trim()}
              onClick={() => {
                toast(`Sent to ${audience.toLowerCase()}`, 'success');
                setTitle('');
                setMsg('');
              }}
            >
              Send now
            </button>
          </div>
        </Panel>
      </div>
      {adding && <PromoDrawer onClose={() => setAdding(false)} />}
    </>
  );
}

function PromoDrawer({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [code, setCode] = useState('');
  const [kind, setKind] = useState('Percent off');
  const [value, setValue] = useState('');
  const [applies, setApplies] = useState('All orders');
  return (
    <Drawer
      title="Create promo code"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button
            className="btn sm"
            disabled={!code.trim() || !(Number(value) > 0)}
            onClick={() => {
              toast(`${code.toUpperCase()} created`, 'success');
              onClose();
            }}
          >
            Create code
          </button>
        </>
      }
    >
      <F label="Code" value={code} onChange={(v) => setCode(v.toUpperCase())} placeholder="FRESH10" />
      <div className="row2">
        <F label="Type" value={kind} onChange={setKind} options={['Percent off', 'Amount off', 'Free delivery']} />
        <F label="Value" type="number" value={value} onChange={setValue} />
      </div>
      <F label="Applies to" value={applies} onChange={setApplies} options={['All orders', 'Retail', 'Wholesale', 'Kitchen', 'First order']} />
    </Drawer>
  );
}

/* ---------------- Support inbox ---------------- */

export function Inbox() {
  const { toast } = useFeedback();
  const [active, setActive] = useState(THREADS[0].id);
  const [threads, setThreads] = useState(THREADS);
  const [reply, setReply] = useState('');
  const t = threads.find((x) => x.id === active) ?? threads[0];

  const send = () => {
    if (!reply.trim()) return;
    setThreads(threads.map((x) => (x.id === t.id ? { ...x, msgs: [...x.msgs, ['me', reply.trim()]], unread: false } : x)));
    setReply('');
  };

  return (
    <>
      <PageHeader title="Support inbox" subtitle={`${threads.filter((x) => x.unread).length} unread conversations`} actions={<button className="btn sm" onClick={() => toast('New message started')}>+ New message</button>} />
      <div className="a-cols" style={{ gridTemplateColumns: 'minmax(220px, 1fr) 2fr' }}>
        <Panel>
          {threads.map((x) => (
            <button key={x.id} className={`a-list-item ${x.id === t.id ? 'on' : ''}`} onClick={() => { setActive(x.id); setThreads(threads.map((y) => (y.id === x.id ? { ...y, unread: false } : y))); }}>
              <Avatar name={x.name} size={32} tone="green" />
              <span style={{ flex: 1, minWidth: 0 }}>
                <b style={{ fontWeight: x.unread ? 700 : 500 }}>{x.name}</b>
                <br />
                <small className="muted">{x.last}</small>
              </span>
              <small className="muted">{x.time}</small>
            </button>
          ))}
        </Panel>
        <Panel title={t.name}>
          <div className="a-chat">
            {t.msgs.map(([who, text], i) => (
              <div key={i} className={who === 'me' ? 'me' : ''}>
                {text}
              </div>
            ))}
          </div>
          <F label="Reply" value={reply} onChange={setReply} rows={2} placeholder="Write a reply…" />
          <div className="a-toolbar" style={{ margin: 0 }}>
            <button className="btn outlined sm" onClick={() => toast('Dispute opened', 'success')}>
              Open dispute
            </button>
            <button className="btn sm" disabled={!reply.trim()} onClick={send}>
              Send
            </button>
          </div>
        </Panel>
      </div>
    </>
  );
}

/* ---------------- App content ---------------- */

export function Content() {
  const { toast } = useFeedback();
  const [live, setLive] = useState<Record<string, boolean>>(() => Object.fromEntries(BANNERS.map((b) => [b.name, b.status === 'Live'])));
  return (
    <>
      <PageHeader
        title="App content"
        subtitle="Banners and sections shown in the app"
        actions={<button className="btn sm" onClick={() => toast('Banner added', 'success')}>+ Add banner</button>}
      />
      <div className="a-cols c32">
        <Panel title="Banners">
          <Table
            rows={BANNERS}
            cols={[
              { h: 'Banner', r: (b) => <b>{b.name}</b> },
              { h: 'Placement', r: (b) => b.placement },
              { h: 'Audience', r: (b) => b.audience },
              { h: 'Status', r: (b) => <Status>{live[b.name] ? 'Live' : b.status === 'Scheduled' ? 'Scheduled' : 'Draft'}</Status> },
              { h: 'On', r: (b) => <Switch on={live[b.name]} label={`${b.name} live`} onChange={(v) => setLive({ ...live, [b.name]: v })} /> },
            ]}
          />
        </Panel>
        <Panel title="Preview">
          <div className="a-hero">
            <small>Straight from the source</small>
            <h2>Real food.<br />Really fresh.</h2>
            <Tag tone="grey">Explore local markets</Tag>
          </div>
        </Panel>
      </div>
    </>
  );
}

/* ---------------- Settings ---------------- */

export function Pricing() {
  const { toast } = useFeedback();
  const [v, setV] = useState({
    cleaning: '1500', cook: '1000', freight: '5000', minFreight: '30000',
    base: '1500', km: '150', free: '25000', rush: '800',
    minUnits: '5', credit: '500000', terms: 'Net 7 days',
    capacity: '50', cutoff: '11:00 AM', lead: '24 hrs',
  });
  const set = (k: keyof typeof v) => (x: string) => setV({ ...v, [k]: x });
  return (
    <>
      <PageHeader
        title="Services & pricing"
        subtitle="Fees applied across the app"
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Changes discarded')}>Discard</button>
            <button className="btn sm" onClick={() => toast('Pricing saved', 'success')}>Save changes</button>
          </>
        }
      />
      <div className="a-cols c11">
        <Panel title="Preparation & cooking">
          <F label="Cleaning, per item (₦)" type="number" value={v.cleaning} onChange={set('cleaning')} />
          <F label="Cook & prep, per order (₦)" type="number" value={v.cook} onChange={set('cook')} />
          <F label="Freight, per 100 kg (₦)" type="number" value={v.freight} onChange={set('freight')} />
          <F label="Minimum freight order (₦)" type="number" value={v.minFreight} onChange={set('minFreight')} />
        </Panel>
        <Panel title="Delivery fees">
          <F label="Base fee (₦)" type="number" value={v.base} onChange={set('base')} />
          <F label="Per extra km (₦)" type="number" value={v.km} onChange={set('km')} />
          <F label="Free delivery over (₦)" type="number" value={v.free} onChange={set('free')} />
          <F label="Rush delivery surcharge (₦)" type="number" value={v.rush} onChange={set('rush')} />
        </Panel>
        <Panel title="Wholesale">
          <F label="Default minimum order (units)" type="number" value={v.minUnits} onChange={set('minUnits')} />
          <F label="Default credit limit (₦)" type="number" value={v.credit} onChange={set('credit')} />
          <F label="Payment terms" value={v.terms} onChange={set('terms')} options={['Pay on order', 'Net 7 days', 'Net 14 days']} />
        </Panel>
        <Panel title="Scheduling">
          <F label="Deliveries per window" type="number" value={v.capacity} onChange={set('capacity')} />
          <F label="Same-day cut-off" value={v.cutoff} onChange={set('cutoff')} />
          <F label="Cancellation window" value={v.lead} onChange={set('lead')} options={['12 hrs', '24 hrs', '48 hrs']} />
        </Panel>
      </div>
    </>
  );
}

export function GeneralSettings() {
  const { toast } = useFeedback();
  const [name, setName] = useState('Gofeira');
  const [email, setEmail] = useState('support@gofeira.ng');
  const [phone, setPhone] = useState('0800 000 0000');
  const [conn, setConn] = useState({ 'Payment gateway': true, 'SMS provider': true, Maps: false, WhatsApp: false });
  return (
    <>
      <PageHeader
        title="General settings"
        subtitle="Company, region and integrations"
        actions={<button className="btn sm" onClick={() => toast('Settings saved', 'success')}>Save changes</button>}
      />
      <div className="a-cols c11">
        <Panel title="Company">
          <F label="Business name" value={name} onChange={setName} />
          <F label="Support email" type="email" value={email} onChange={setEmail} />
          <F label="Support phone" value={phone} onChange={setPhone} />
        </Panel>
        <div className="a-stack">
          <Panel title="Region">
            <Facts rows={[['Currency', 'Nigerian naira (₦)'], ['Time zone', 'Africa/Lagos'], ['Language', 'English']]} />
          </Panel>
          <Panel title="Integrations">
            {(Object.keys(conn) as (keyof typeof conn)[]).map((k) => (
              <ToggleRow key={k} label={k} hint={conn[k] ? 'Connected' : 'Not set up'} on={conn[k]} onChange={(on) => { setConn({ ...conn, [k]: on }); toast(on ? `${k} connected` : `${k} disconnected`); }} />
            ))}
          </Panel>
        </div>
      </div>
    </>
  );
}
