import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../../lib/format';
import { useFeedback } from '../../../state/feedback';
import { KV, PageHeader, Panel } from '../../../seller/ui';
import { CHEFS, ORDERS, ORDER_ITEMS, ORDER_STEPS, RIDERS } from '../data';
import { Choice, Drawer, F, Facts, Modal, Search, Select, Stepper, Status, Table, Tabs, Tag, Toolbar } from '../ui';

const TABS = ['All 86', 'New 12', 'Preparing', 'Out for delivery 21', 'Delivered', 'Cancelled'];

export function OrderList() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [tab, setTab] = useState(TABS[0]);
  const [q, setQ] = useState('');
  const [mode, setMode] = useState('Mode');
  const [market, setMarket] = useState('Market');
  const [creating, setCreating] = useState(false);

  const rows = ORDERS.filter((o) => {
    const t = tab.replace(/ \d+$/, '');
    const okTab =
      t === 'All' ||
      (t === 'New' && ['Pending', 'Confirmed'].includes(o.status)) ||
      (t === 'Preparing' && ['Packing', 'Cleaning'].includes(o.status)) ||
      o.status === t;
    const okQ = !q || (o.id + o.customer).toLowerCase().includes(q.toLowerCase());
    return okTab && okQ && (mode === 'Mode' || o.mode === mode) && (market === 'Market' || o.market === market);
  });

  return (
    <>
      <PageHeader
        title="Orders"
        subtitle="Retail and wholesale, today"
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Orders export started', 'success')}>
              Export
            </button>
            <button className="btn sm" onClick={() => setCreating(true)}>
              + Create order
            </button>
          </>
        }
      />
      <Tabs tabs={TABS} value={tab} onChange={setTab} />
      <Toolbar>
        <Search value={q} onChange={setQ} placeholder="Search order or customer" />
        <Select label="Mode" value={mode} onChange={setMode} options={['Mode', 'Retail', 'Wholesale']} />
        <Select
          label="Market"
          value={market}
          onChange={setMarket}
          options={['Market', ...Array.from(new Set(ORDERS.map((o) => o.market)))]}
        />
      </Toolbar>
      <Panel>
        <Table
          rows={rows}
          empty="No orders match."
          onRow={(o) => navigate(o.services.includes('Freight') && o.status === 'Pending' ? `/admin/orders/${o.id}/freight` : `/admin/orders/${o.id}`)}
          cols={[
            { h: 'Order', r: (o) => <span className="link-cell">#{o.id}</span> },
            { h: 'Customer', r: (o) => o.customer },
            { h: 'Market', r: (o) => o.market },
            { h: 'Mode', r: (o) => <Tag tone={o.mode === 'Retail' ? 'blue' : 'amber'}>{o.mode}</Tag> },
            { h: 'Services', r: (o) => (o.services.length ? o.services.map((s) => <Tag key={s} tone="grey">{s}</Tag>).reduce<React.ReactNode[]>((a, t) => [...a, ' ', t], []) : '—') },
            { h: 'Delivery window', r: (o) => o.window },
            { h: 'Total', r: (o) => naira(o.total) },
            { h: 'Status', r: (o) => <Status>{o.status}</Status> },
          ]}
        />
      </Panel>
      {creating && <CreateOrder onClose={() => setCreating(false)} />}
    </>
  );
}

function CreateOrder({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [customer, setCustomer] = useState('Tunde Bakare · 0803 234 5678');
  const [market, setMarket] = useState('Ikeja Central Market');
  const [item, setItem] = useState('Fresh Roma tomatoes');
  const [qty, setQty] = useState('1');
  const [svc, setSvc] = useState<string[]>(['Cleaning']);
  const [address, setAddress] = useState('');
  const [pay, setPay] = useState('Card');

  return (
    <Drawer
      title="Create order"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button
            className="btn sm"
            disabled={!address.trim() || Number(qty) < 1}
            onClick={() => {
              toast('Order GF-20482 created', 'success');
              onClose();
            }}
          >
            Create order
          </button>
        </>
      }
    >
      <F label="Customer" value={customer} onChange={setCustomer} options={['Tunde Bakare · 0803 234 5678', 'Amaka Obi · 0802 111 2233', 'New customer']} />
      <F label="Market" value={market} onChange={setMarket} options={['Ikeja Central Market', 'Yaba Market', 'Mile 12 Market']} />
      <div className="row2">
        <F label="Item" value={item} onChange={setItem} options={['Fresh Roma tomatoes', 'Premium long grain rice', 'Cucumbers']} />
        <F label="Qty" type="number" value={qty} onChange={setQty} />
      </div>
      <div className="field">
        <label>Services</label>
        {['Cleaning', 'Cook', 'Freight'].map((s) => (
          <label key={s} className="a-chk" style={{ fontWeight: 400 }}>
            <input type="checkbox" checked={svc.includes(s)} onChange={(e) => setSvc(e.target.checked ? [...svc, s] : svc.filter((x) => x !== s))} />
            {s}
          </label>
        ))}
      </div>
      <F label="Delivery address" value={address} onChange={setAddress} placeholder="12 Alter Street, Ikeja" />
      <F label="Payment" value={pay} onChange={setPay} options={['Card', 'Bank transfer', 'Cash on delivery']} />
    </Drawer>
  );
}

type Dialog = null | 'assign' | 'refund' | 'status' | 'cancel';

export function OrderDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const base = ORDERS.find((o) => o.id === id) ?? ORDERS[0];
  const [status, setStatus] = useState(base.status);
  const [dialog, setDialog] = useState<Dialog>(null);
  const [rider, setRider] = useState<string | null>(null);

  const current = Math.max(0, ORDER_STEPS.indexOf(status));
  const subtotal = ORDER_ITEMS.reduce((s, i) => s + i.qty * i.price, 0);
  const fee = 1500;
  const services = 2500;
  const cancelled = status === 'Cancelled';

  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/orders')}
        title={`Order #${base.id}`}
        subtitle={`${base.mode} · ${base.market}`}
        actions={
          <>
            <button className="btn outlined sm red-o" disabled={cancelled} onClick={() => setDialog('refund')}>
              Refund
            </button>
            <button className="btn outlined sm" disabled={cancelled} onClick={() => setDialog('assign')}>
              Assign rider & cook
            </button>
            <button className="btn sm" disabled={cancelled} onClick={() => setDialog('status')}>
              Update status
            </button>
          </>
        }
      />
      <div style={{ marginBottom: 14 }}>
        <Status>{status}</Status>
        {rider && (
          <span className="muted" style={{ marginLeft: 10 }}>
            Rider: {rider}
          </span>
        )}
      </div>
      {!cancelled && <Stepper steps={ORDER_STEPS} current={current} />}
      {cancelled && <div className="a-banner red">This order was cancelled.</div>}

      <div className="a-cols c21">
        <div className="a-stack">
          <Panel title="Items">
            <Table
              rows={ORDER_ITEMS}
              cols={[
                { h: 'Item', r: (i) => <b>{i.name}</b> },
                { h: 'Unit', r: (i) => i.unit },
                { h: 'Qty', r: (i) => i.qty },
                { h: 'Price', align: 'right', r: (i) => naira(i.qty * i.price) },
              ]}
            />
          </Panel>
          <Panel title="Services">
            <Facts rows={[['Cleaning', 'Per item · ' + naira(1500)], ['Cook & prep', naira(1000)], ['Note', 'Please pack peppers separately']]} />
          </Panel>
        </div>
        <div className="a-stack">
          <Panel title="Customer">
            <Facts rows={[['Name', base.customer], ['Phone', '0803 234 5678'], ['Orders', '18']]} />
          </Panel>
          <Panel title="Delivery">
            <Facts rows={[['Address', '12 Alter Street, Ikeja'], ['Window', base.window], ['Fee', naira(fee)]]} />
          </Panel>
          <Panel title="Payment">
            <KV label="Subtotal" value={naira(subtotal)} />
            <KV label="Services" value={naira(services)} />
            <KV label="Delivery" value={naira(fee)} />
            <hr />
            <KV total label="Total" value={naira(subtotal + services + fee)} />
          </Panel>
        </div>
      </div>

      {dialog === 'assign' && (
        <AssignDialog
          onClose={() => setDialog(null)}
          onAssign={(r, c) => {
            setRider(r);
            setDialog(null);
            toast(`${r} and ${c} assigned`, 'success');
          }}
        />
      )}
      {dialog === 'refund' && <RefundDialog total={subtotal + services + fee} onClose={() => setDialog(null)} />}
      {dialog === 'status' && (
        <StatusDialog
          current={status}
          onClose={() => setDialog(null)}
          onSave={(s) => {
            setStatus(s);
            setDialog(null);
            toast(`Order marked ${s.toLowerCase()}`, 'success');
          }}
        />
      )}
      {!cancelled && (
        <div className="a-toolbar" style={{ marginTop: 16 }}>
          <button
            className="btn link"
            style={{ color: 'var(--error)', padding: 0 }}
            onClick={() => setDialog('cancel')}
          >
            Cancel this order
          </button>
        </div>
      )}
      {dialog === 'cancel' && (
        <CancelDialog
          id={base.id}
          onClose={() => setDialog(null)}
          onCancel={() => {
            setStatus('Cancelled');
            setDialog(null);
            toast('Order cancelled', 'success');
          }}
        />
      )}
    </>
  );
}

function AssignDialog({ onClose, onAssign }: { onClose: () => void; onAssign: (rider: string, chef: string) => void }) {
  const free = RIDERS.filter((r) => r.status === 'Active');
  const [rider, setRider] = useState(free[0].name);
  const [chef, setChef] = useState(CHEFS[0].name);
  return (
    <Modal
      title="Assign rider & cook"
      subtitle="Order #GF-20481 · Ikeja"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button className="btn sm" onClick={() => onAssign(rider, chef)}>
            Assign
          </button>
        </>
      }
    >
      <label style={{ fontSize: 12, fontWeight: 600 }}>Rider</label>
      <Choice
        value={rider}
        onChange={setRider}
        options={free.map((r) => ({ value: r.name, label: r.name, hint: `${r.zone} · ${r.active} active`, right: `★ ${r.rating}` }))}
      />
      <F label="Cook" value={chef} onChange={setChef} options={CHEFS.map((c) => c.name)} />
    </Modal>
  );
}

function RefundDialog({ total, onClose }: { total: number; onClose: () => void }) {
  const { toast } = useFeedback();
  const [amount, setAmount] = useState(String(total));
  const [reason, setReason] = useState('Missing item');
  const [note, setNote] = useState('');
  const n = Number(amount);
  const ok = n > 0 && n <= total;
  return (
    <Modal
      title="Issue a refund"
      subtitle={`Up to ${naira(total)} can be refunded for this order.`}
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button
            className="btn sm red-o"
            disabled={!ok}
            onClick={() => {
              toast(`Refund of ${naira(n)} issued`, 'success');
              onClose();
            }}
          >
            Refund {ok ? naira(n) : ''}
          </button>
        </>
      }
    >
      <F label="Amount (₦)" type="number" value={amount} onChange={setAmount} hint={n > total ? 'More than the order total.' : undefined} />
      <F label="Reason" value={reason} onChange={setReason} options={['Missing item', 'Poor quality', 'Late delivery', 'Wrong item', 'Other']} />
      <F label="Note to customer (optional)" value={note} onChange={setNote} rows={3} />
    </Modal>
  );
}

function StatusDialog({ current, onClose, onSave }: { current: string; onClose: () => void; onSave: (s: string) => void }) {
  const [value, setValue] = useState(ORDER_STEPS.includes(current) ? current : ORDER_STEPS[0]);
  return (
    <Modal
      title="Update status"
      subtitle="The customer is notified when the status changes."
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button className="btn sm" onClick={() => onSave(value)}>
            Update status
          </button>
        </>
      }
    >
      <Choice value={value} onChange={setValue} options={ORDER_STEPS.map((s) => ({ value: s, label: s, right: s === current ? 'Current' : undefined }))} />
    </Modal>
  );
}

function CancelDialog({ id, onClose, onCancel }: { id: string; onClose: () => void; onCancel: () => void }) {
  const [reason, setReason] = useState('Customer request');
  const [refund, setRefund] = useState('full');
  return (
    <Modal
      title={`Cancel order #${id}?`}
      subtitle="This can’t be undone."
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Keep order
          </button>
          <button className="btn sm red-o" onClick={onCancel}>
            Cancel order
          </button>
        </>
      }
    >
      <F label="Reason" value={reason} onChange={setReason} options={['Customer request', 'Out of stock', 'Seller unavailable', 'Payment failed', 'Other']} />
      <label style={{ fontSize: 12, fontWeight: 600 }}>Refund</label>
      <Choice
        value={refund}
        onChange={setRefund}
        options={[
          { value: 'full', label: 'Full refund to card', right: '₦65,500' },
          { value: 'credit', label: 'Credit to wallet' },
          { value: 'none', label: 'No refund' },
        ]}
      />
    </Modal>
  );
}

export function FreightQuote() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [vehicle, setVehicle] = useState('Truck (3 t)');
  const [cost, setCost] = useState('48000');
  const [eta, setEta] = useState('Sat 24 Oct, 8–10 AM');
  const [note, setNote] = useState('');
  const base = ORDERS.find((o) => o.id === id) ?? ORDERS[4];
  const goods = 200500;
  const freight = Number(cost) || 0;

  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/orders')}
        title="Freight quote"
        subtitle={`Order #${base.id} · ${base.customer}`}
        actions={
          <>
            <button className="btn outlined sm" onClick={() => navigate('/admin/orders')}>
              Cancel
            </button>
            <button
              className="btn sm"
              disabled={freight <= 0}
              onClick={() => {
                toast('Quote sent to the customer', 'success');
                navigate('/admin/orders');
              }}
            >
              Send quote
            </button>
          </>
        }
      />
      <div className="a-cols c21">
        <Panel title="Order items">
          <Table
            rows={[
              { name: 'Premium long grain rice', unit: 'Bag · 25 kg', qty: 4, weight: '100 kg' },
              { name: 'Fresh Roma tomatoes', unit: 'Basket · 12 kg', qty: 6, weight: '72 kg' },
            ]}
            cols={[
              { h: 'Item', r: (i) => <b>{i.name}</b> },
              { h: 'Unit', r: (i) => i.unit },
              { h: 'Qty', r: (i) => i.qty },
              { h: 'Weight', r: (i) => i.weight },
            ]}
          />
          <p className="muted" style={{ marginTop: 12 }}>Total load about 172 kg · Wuse Market to Gwarinpa</p>
        </Panel>
        <Panel title="Quote">
          <F label="Vehicle" value={vehicle} onChange={setVehicle} options={['Van', 'Truck (3 t)', 'Truck (7 t)']} />
          <F label="Freight cost (₦)" type="number" value={cost} onChange={setCost} />
          <F label="Estimated delivery" value={eta} onChange={setEta} />
          <F label="Note to customer (optional)" value={note} onChange={setNote} rows={2} />
          <hr />
          <KV label="Goods" value={naira(goods)} />
          <KV label="Freight" value={naira(freight)} />
          <KV total label="Total" value={naira(goods + freight)} />
        </Panel>
      </div>
    </>
  );
}
