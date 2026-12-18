import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../../lib/format';
import { useFeedback } from '../../../state/feedback';
import { PageHeader, Panel } from '../../../seller/ui';
import { CUSTOMERS, ORDERS, PAYOUTS, REFUNDS, TRANSACTIONS, WHOLESALE, WHOLESALE_PRICES } from '../data';
import { Avatar, F, Facts, Kpi, KpiRow, Modal, ProductThumb, Search, Select, Status, Table, Tabs, Tag, Toolbar } from '../ui';

/* ---------------- Customers ---------------- */

export function Customers() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [q, setQ] = useState('');
  const [mode, setMode] = useState('Mode');
  const [status, setStatus] = useState('Status');
  const rows = CUSTOMERS.filter(
    (c) =>
      (!q || (c.name + c.email).toLowerCase().includes(q.toLowerCase())) &&
      (mode === 'Mode' || c.mode === mode) &&
      (status === 'Status' || c.status === status),
  );
  return (
    <>
      <PageHeader
        title="Customers"
        subtitle={`${CUSTOMERS.length} customers`}
        actions={
          <button className="btn outlined sm" onClick={() => toast('Customers export started', 'success')}>
            Export
          </button>
        }
      />
      <Toolbar>
        <Search value={q} onChange={setQ} placeholder="Search name or email" />
        <Select label="Mode" value={mode} onChange={setMode} options={['Mode', 'Retail', 'Wholesale']} />
        <Select label="Status" value={status} onChange={setStatus} options={['Status', 'Active', 'Blocked']} />
      </Toolbar>
      <Panel>
        <Table
          rows={rows}
          empty="No customers match."
          onRow={(c) => navigate(`/admin/customers/${c.id}`)}
          cols={[
            { h: 'Customer', r: (c) => <span className="cellname"><Avatar name={c.name} size={30} tone="green" /><span style={{ marginLeft: 10 }}><b>{c.name}</b><small>{c.email}</small></span></span> },
            { h: 'Orders', r: (c) => c.orders },
            { h: 'Spent', r: (c) => naira(c.spent) },
            { h: 'Mode', r: (c) => <Tag tone={c.mode === 'Retail' ? 'blue' : 'amber'}>{c.mode}</Tag> },
            { h: 'Last order', r: (c) => c.last },
            { h: 'Status', r: (c) => <Status>{c.status}</Status> },
          ]}
        />
      </Panel>
    </>
  );
}

export function CustomerDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const c = CUSTOMERS.find((x) => x.id === id) ?? CUSTOMERS[0];
  const [status, setStatus] = useState(c.status);
  const [blocking, setBlocking] = useState(false);
  const [reason, setReason] = useState('Repeated failed deliveries');
  const [note, setNote] = useState('');
  const blocked = status === 'Blocked';

  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/customers')}
        title={c.name}
        subtitle={`Customer since Oct 2025`}
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Message sent', 'success')}>
              Send message
            </button>
            <button
              className={`btn sm ${blocked ? '' : 'outlined red-o'}`}
              onClick={() => (blocked ? (setStatus('Active'), toast(`${c.name} unblocked`, 'success')) : setBlocking(true))}
            >
              {blocked ? 'Unblock' : 'More'}
            </button>
          </>
        }
      />
      <div style={{ marginBottom: 14 }}>
        <Status>{status}</Status>
      </div>
      <KpiRow>
        <Kpi label="Orders" value={String(c.orders)} />
        <Kpi label="Total spent" value={naira(c.spent)} />
        <Kpi label="Average order" value={naira(Math.round(c.spent / c.orders))} />
        <Kpi label="Last order" value={c.last} change="Today" tone="grey" />
      </KpiRow>
      <div className="a-cols c21">
        <Panel title="Recent orders" action="View all" onAction={() => navigate('/admin/orders')}>
          <Table
            rows={ORDERS.slice(0, 4)}
            onRow={(o) => navigate(`/admin/orders/${o.id}`)}
            cols={[
              { h: 'Order', r: (o) => <span className="link-cell">#{o.id}</span> },
              { h: 'Date', r: (o) => o.window },
              { h: 'Total', r: (o) => naira(o.total) },
              { h: 'Status', r: (o) => <Status>{o.status}</Status> },
            ]}
          />
        </Panel>
        <div className="a-stack">
          <Panel title="Details">
            <Facts rows={[['Email', c.email], ['Phone', '0803 234 5678'], ['Mode', c.mode], ['Business', c.mode === 'Wholesale' ? 'Verified' : '—']]} />
          </Panel>
          <Panel title="Addresses">
            <Facts rows={[['Home', '12 Alter Street, Ikeja'], ['Warehouse', 'Ikeja industrial estate']]} />
          </Panel>
        </div>
      </div>
      {blocking && (
        <Modal
          title={`Block ${c.name}?`}
          subtitle="They won’t be able to place orders. Open orders still go out."
          onClose={() => setBlocking(false)}
          actions={
            <>
              <button className="btn outlined sm" onClick={() => setBlocking(false)}>
                Cancel
              </button>
              <button
                className="btn sm red-o"
                onClick={() => {
                  setStatus('Blocked');
                  setBlocking(false);
                  toast(`${c.name} blocked`);
                }}
              >
                Block customer
              </button>
            </>
          }
        >
          <F label="Reason" value={reason} onChange={setReason} options={['Repeated failed deliveries', 'Fraud', 'Abusive behaviour', 'Other']} />
          <F label="Note (optional)" value={note} onChange={setNote} rows={3} placeholder="Visible to admins only" />
        </Modal>
      )}
    </>
  );
}

/* ---------------- Wholesale ---------------- */

export function Wholesale() {
  const { toast } = useFeedback();
  const [tab, setTab] = useState('Accounts');
  const [accounts, setAccounts] = useState(WHOLESALE);
  const [reviewing, setReviewing] = useState<(typeof WHOLESALE)[number] | null>(null);
  const [terms, setTerms] = useState('Net 7 days');
  const [limit, setLimit] = useState('500000');
  const [note, setNote] = useState('');
  const [prices, setPrices] = useState(WHOLESALE_PRICES.map((p) => ({ ...p, price: String(p.price), tier: String(p.tier) })));

  const decide = (status: 'Approved' | 'Rejected') => {
    if (!reviewing) return;
    setAccounts(accounts.map((a) => (a === reviewing ? { ...a, status } : a)));
    toast(`${reviewing.name} ${status.toLowerCase()}`, status === 'Approved' ? 'success' : 'info');
    setReviewing(null);
  };

  return (
    <>
      <PageHeader
        title={tab === 'Accounts' ? 'Wholesale accounts' : 'Wholesale pricing'}
        subtitle={tab === 'Accounts' ? 'Review business buyers' : 'Bulk prices and minimum quantities'}
        actions={
          tab === 'Accounts' ? (
            <button className="btn sm" onClick={() => toast('Invite sent', 'success')}>
              + Invite business
            </button>
          ) : (
            <>
              <button className="btn outlined sm" onClick={() => toast('Import started', 'success')}>
                Import
              </button>
              <button className="btn sm" onClick={() => toast('Pricing saved', 'success')}>
                Save changes
              </button>
            </>
          )
        }
      />
      <Tabs tabs={['Accounts', 'Pricing']} value={tab} onChange={setTab} />
      <Panel>
        {tab === 'Accounts' ? (
          <Table
            rows={accounts}
            cols={[
              { h: 'Business', r: (a) => <span><b>{a.name}</b><br /><small className="muted">{a.owner}</small></span> },
              { h: 'CAC', r: (a) => a.cac },
              { h: 'Volume', r: (a) => a.volume },
              { h: 'Requested', r: (a) => a.requested },
              { h: 'Status', r: (a) => <Status>{a.status}</Status> },
              {
                h: '',
                align: 'right',
                r: (a) => (
                  <button className="btn outlined sm" onClick={() => setReviewing(a)}>
                    {a.status === 'Approved' || a.status === 'Rejected' ? 'View' : 'Review'}
                  </button>
                ),
              },
            ]}
          />
        ) : (
          <Table
            rows={prices}
            cols={[
              { h: 'Item', r: (p) => <span className="cellname"><ProductThumb emoji={p.emoji} /><b>{p.name}</b></span> },
              { h: 'Unit', r: (p) => p.unit },
              { h: 'Min. qty', r: (p) => p.min },
              { h: 'Price', r: (p) => <input className="a-select" style={{ width: 110 }} value={p.price} aria-label={`${p.name} price`} onChange={(e) => setPrices(prices.map((x) => (x === p ? { ...x, price: e.target.value } : x)))} /> },
              { h: 'Volume price', r: (p) => <input className="a-select" style={{ width: 110 }} value={p.tier} aria-label={`${p.name} volume price`} onChange={(e) => setPrices(prices.map((x) => (x === p ? { ...x, tier: e.target.value } : x)))} /> },
            ]}
          />
        )}
      </Panel>
      {reviewing && (
        <Modal
          title={`Review ${reviewing.name}`}
          subtitle={`Requested ${reviewing.requested.toLowerCase()}`}
          onClose={() => setReviewing(null)}
          actions={
            reviewing.status === 'Approved' ? (
              <button className="btn outlined sm" onClick={() => setReviewing(null)}>
                Close
              </button>
            ) : (
              <>
                <button className="btn outlined sm red-o" onClick={() => decide('Rejected')}>
                  Reject
                </button>
                <button className="btn sm" onClick={() => decide('Approved')}>
                  Approve account
                </button>
              </>
            )
          }
        >
          <Facts rows={[['CAC certificate', <Tag key="a">Verified</Tag>], ['Director ID', <Tag key="b">Verified</Tag>], ['Delivery address', 'Ikeja, Lagos'], ['Expected volume', reviewing.volume]]} />
          <div style={{ height: 12 }} />
          <F label="Pricing tier" value="Standard wholesale" onChange={() => undefined} options={['Standard wholesale', 'Volume tier 1', 'Volume tier 2']} />
          <div className="row2">
            <F label="Payment terms" value={terms} onChange={setTerms} options={['Pay on order', 'Net 7 days', 'Net 14 days']} />
            <F label="Credit limit (₦)" type="number" value={limit} onChange={setLimit} />
          </div>
          <F label="Note (optional)" value={note} onChange={setNote} rows={2} />
        </Modal>
      )}
    </>
  );
}

/* ---------------- Payments ---------------- */

export function Payments() {
  const { toast } = useFeedback();
  const [tab, setTab] = useState('Transactions');
  const [run, setRun] = useState(false);
  const [paid, setPaid] = useState(false);
  const pending = PAYOUTS.filter((p) => p.status === 'Pending');
  const total = pending.reduce((s, p) => s + p.payout, 0);

  return (
    <>
      <PageHeader
        title="Payments"
        subtitle="Money in, payouts out and refunds"
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Payments export started', 'success')}>
              Export
            </button>
            {tab === 'Payouts' && (
              <button className="btn sm" disabled={paid} onClick={() => setRun(true)}>
                Run payout
              </button>
            )}
          </>
        }
      />
      <KpiRow>
        <Kpi label="Collected" value="₦12.4M" change="+9% vs last wk" />
        <Kpi label="Delivered today" value="₦3.1M" change="+5%" />
        <Kpi label="Refunds today" value="₦210K" change="3 pending" tone="red" />
        <Kpi label="Pending payouts" value={paid ? '₦0' : naira(total)} change={paid ? 'All paid' : 'Due Fri'} tone={paid ? 'green' : 'amber'} />
      </KpiRow>
      <Tabs tabs={['Transactions', 'Payouts', 'Refunds']} value={tab} onChange={setTab} />
      {tab === 'Payouts' && !paid && <div className="a-banner">Payouts are processed every Friday. Sellers with failed bank details are skipped.</div>}
      <Panel>
        {tab === 'Transactions' && (
          <Table
            rows={TRANSACTIONS}
            cols={[
              { h: 'Reference', r: (t) => <b>{t.ref}</b> },
              { h: 'Order', r: (t) => <span className="link-cell">#{t.order}</span> },
              { h: 'Customer', r: (t) => t.customer },
              { h: 'Method', r: (t) => t.method },
              { h: 'Amount', r: (t) => naira(t.amount) },
              { h: 'Status', r: (t) => <Status>{t.status}</Status> },
              { h: 'Date', r: (t) => t.date },
            ]}
          />
        )}
        {tab === 'Payouts' && (
          <Table
            rows={PAYOUTS.map((p) => (paid && p.status === 'Pending' ? { ...p, status: 'Paid' } : p))}
            cols={[
              { h: 'Seller', r: (p) => <b>{p.seller}</b> },
              { h: 'Market', r: (p) => p.market },
              { h: 'Period', r: (p) => p.period },
              { h: 'Orders', r: (p) => p.orders },
              { h: 'Gross', r: (p) => naira(p.gross) },
              { h: 'Fee', r: (p) => naira(p.fee) },
              { h: 'Payout', r: (p) => <b>{naira(p.payout)}</b> },
              { h: 'Status', r: (p) => <Status>{p.status}</Status> },
            ]}
          />
        )}
        {tab === 'Refunds' && (
          <Table
            rows={REFUNDS}
            cols={[
              { h: 'Order', r: (r) => <span className="link-cell">#{r.order}</span> },
              { h: 'Customer', r: (r) => r.customer },
              { h: 'Amount', r: (r) => naira(r.amount) },
              { h: 'Reason', r: (r) => r.reason },
              { h: 'Date', r: (r) => r.date },
              { h: 'Status', r: (r) => <Status>{r.status}</Status> },
            ]}
          />
        )}
      </Panel>
      {run && (
        <Modal
          title="Run payout?"
          subtitle={`${pending.length} sellers will be paid for orders delivered 16–22 Oct.`}
          onClose={() => setRun(false)}
          actions={
            <>
              <button className="btn outlined sm" onClick={() => setRun(false)}>
                Cancel
              </button>
              <button
                className="btn sm"
                onClick={() => {
                  setPaid(true);
                  setRun(false);
                  toast('Payout run started', 'success');
                }}
              >
                Run payout
              </button>
            </>
          }
        >
          <Facts rows={[['Total payout', <b key="t">{naira(total)}</b>], ['From', 'Gofeira settlement account'], ['When', 'Now']]} />
          <div className="a-banner" style={{ marginTop: 12, marginBottom: 0 }}>This can’t be undone once started.</div>
        </Modal>
      )}
    </>
  );
}
