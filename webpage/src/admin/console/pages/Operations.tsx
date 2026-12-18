import { useState } from 'react';
import { useFeedback } from '../../../state/feedback';
import { PageHeader, Panel } from '../../../seller/ui';
import { CHEFS, ORDERS, RIDERS } from '../data';
import { Avatar, Drawer, F, Facts, Select, Status, Table, Tabs, Tag, Toolbar } from '../ui';

/* ---------------- Delivery ---------------- */

const WINDOWS = [
  { slot: '8–10 AM', cap: 40, booked: 31, fee: 1500 },
  { slot: '10 AM–12', cap: 40, booked: 38, fee: 1500 },
  { slot: '12–2 PM', cap: 50, booked: 50, fee: 1800 },
  { slot: '2–4 PM', cap: 50, booked: 27, fee: 1500 },
  { slot: '4–6 PM', cap: 40, booked: 12, fee: 1200 },
];

export function Delivery() {
  const { toast } = useFeedback();
  const [tab, setTab] = useState('Dispatch');
  const waiting = ORDERS.filter((o) => ['Confirmed', 'Pending', 'Packing'].includes(o.status));
  const [picked, setPicked] = useState<string[]>([waiting[0]?.id, waiting[1]?.id].filter(Boolean));
  const [windows, setWindows] = useState(WINDOWS);

  return (
    <>
      <PageHeader
        title={tab === 'Dispatch' ? 'Dispatch' : 'Delivery windows'}
        subtitle={tab === 'Dispatch' ? `${waiting.length} orders waiting for a rider` : 'Set capacity and fees per slot'}
        actions={
          tab === 'Dispatch' ? (
            <>
              <button className="btn outlined sm" onClick={() => { setPicked(waiting.map((o) => o.id)); toast('Auto-assigned to the nearest riders', 'success'); }}>
                Auto assign
              </button>
              <button
                className="btn sm"
                disabled={!picked.length}
                onClick={() => {
                  toast(`${picked.length} orders assigned`, 'success');
                  setPicked([]);
                }}
              >
                Assign selected
              </button>
            </>
          ) : (
            <>
              <button className="btn outlined sm" onClick={() => toast('Slot added')}>
                Block a session
              </button>
              <button className="btn sm" onClick={() => toast('Capacity saved', 'success')}>
                Add capacity
              </button>
            </>
          )
        }
      />
      <Tabs tabs={['Dispatch', 'Windows']} value={tab} onChange={setTab} />
      {tab === 'Dispatch' ? (
        <div className="a-cols c11">
          <div style={{ display: 'contents' }}>
            <Panel title="Waiting for rider">
              {waiting.map((o) => (
                <label key={o.id} className="a-chk" style={{ justifyContent: 'space-between', padding: '9px 0', borderTop: '1px solid var(--divider)' }}>
                  <span style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
                    <input type="checkbox" checked={picked.includes(o.id)} onChange={(e) => setPicked(e.target.checked ? [...picked, o.id] : picked.filter((x) => x !== o.id))} />
                    <span>
                      <b>#{o.id}</b>
                      <br />
                      <small className="muted">{o.market} · {o.window}</small>
                    </span>
                  </span>
                  <Tag tone="amber">{o.mode}</Tag>
                </label>
              ))}
            </Panel>
            <Panel title="Live map">
              <div className="a-map" role="img" aria-label="Riders and orders on a map">
                {[[20, 30], [45, 60], [70, 25], [60, 75], [30, 70]].map(([x, y], i) => (
                  <i key={i} className={i % 2 ? 'o' : ''} style={{ left: `${x}%`, top: `${y}%` }} />
                ))}
              </div>
              <div className="a-toolbar" style={{ marginTop: 10, fontSize: 12 }}>
                <span style={{ color: 'var(--primary)' }}>● Riders</span>
                <span style={{ color: 'var(--brand-orange)' }}>● Orders</span>
              </div>
            </Panel>
          </div>
        </div>
      ) : (
        <div className="a-cols c21">
          <Panel>
            <Table
              rows={windows}
              cols={[
                { h: 'Slot', r: (w) => <b>{w.slot}</b> },
                { h: 'Capacity', r: (w) => <input className="a-select" style={{ width: 80 }} value={w.cap} aria-label={`${w.slot} capacity`} onChange={(e) => setWindows(windows.map((x) => (x === w ? { ...x, cap: Number(e.target.value) || 0 } : x)))} /> },
                { h: 'Booked', r: (w) => `${w.booked} / ${w.cap}` },
                { h: 'Fee', r: (w) => `₦${w.fee.toLocaleString()}` },
                { h: 'Status', r: (w) => <Status>{w.booked >= w.cap ? 'Full' : w.booked / w.cap > 0.85 ? 'Low' : 'Open'}</Status> },
              ]}
            />
          </Panel>
          <Panel title="Window rules">
            <Facts rows={[['Daily cut-off', '10:00 PM'], ['Same-day cut-off', '11:00 AM'], ['Max per rider', '8 stops'], ['Peak surcharge', '₦300']]} />
          </Panel>
        </div>
      )}
    </>
  );
}

/* ---------------- Riders ---------------- */

export function Riders() {
  const { toast } = useFeedback();
  const [zone, setZone] = useState('Zone');
  const [status, setStatus] = useState('Status');
  const [adding, setAdding] = useState(false);
  const rows = RIDERS.filter((r) => (zone === 'Zone' || r.zone === zone) && (status === 'Status' || r.status === status));

  return (
    <>
      <PageHeader
        title="Riders"
        subtitle={`${RIDERS.length} riders · ${RIDERS.filter((r) => r.status === 'Active').length} on duty`}
        actions={
          <button className="btn sm" onClick={() => setAdding(true)}>
            + Add rider
          </button>
        }
      />
      <Toolbar>
        <Select label="Zone" value={zone} onChange={setZone} options={['Zone', ...Array.from(new Set(RIDERS.map((r) => r.zone)))]} />
        <Select label="Status" value={status} onChange={setStatus} options={['Status', 'Active', 'Off duty', 'Pending']} />
      </Toolbar>
      <Panel>
        <Table
          rows={rows}
          empty="No riders match."
          cols={[
            { h: 'Rider', r: (r) => <span className="cellname"><Avatar name={r.name} size={30} tone="green" /><b style={{ marginLeft: 10 }}>{r.name}</b></span> },
            { h: 'Phone', r: (r) => r.phone },
            { h: 'Zone', r: (r) => r.zone },
            { h: 'Active', r: (r) => r.active },
            { h: 'Deliveries today', r: (r) => r.today },
            { h: 'Rating', r: (r) => `★ ${r.rating}` },
            { h: 'Status', r: (r) => <Status>{r.status}</Status> },
            {
              h: '',
              align: 'right',
              r: (r) =>
                r.status === 'Pending' ? (
                  <button className="btn sm" onClick={() => toast(`${r.name} approved`, 'success')}>
                    Approve
                  </button>
                ) : null,
            },
          ]}
        />
      </Panel>
      {adding && <AddRider onClose={() => setAdding(false)} />}
    </>
  );
}

function AddRider({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [vehicle, setVehicle] = useState('Bike');
  const [zone, setZone] = useState('Ikeja');
  return (
    <Drawer
      title="Add rider"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={onClose}>
            Cancel
          </button>
          <button
            className="btn sm"
            disabled={!name.trim() || phone.replace(/\D/g, '').length < 10}
            onClick={() => {
              toast(`${name} added`, 'success');
              onClose();
            }}
          >
            Add rider
          </button>
        </>
      }
    >
      <F label="Full name" value={name} onChange={setName} />
      <F label="Phone" value={phone} onChange={setPhone} placeholder="0803 000 0000" />
      <div className="row2">
        <F label="Vehicle" value={vehicle} onChange={setVehicle} options={['Bike', 'Van']} />
        <F label="Zone" value={zone} onChange={setZone} options={['Ikeja', 'Yaba', 'Surulere', 'Mile 12']} />
      </div>
      <button className="upload" onClick={() => toast('Document upload is not connected yet')}>
        <span>⬆</span> Upload driver’s licence
      </button>
    </Drawer>
  );
}

/* ---------------- Chefs ---------------- */

const BOOKINGS = [
  { ref: 'CB-0241', customer: 'Tunde Bakare', date: 'Sat 24 Oct', time: '10 AM', guests: 8, chef: 'Chef Ngozi', status: 'Confirmed' },
  { ref: 'CB-0240', customer: 'Amaka Obi', date: 'Sat 24 Oct', time: '2 PM', guests: 5, chef: 'Chef Bayo', status: 'Confirmed' },
  { ref: 'CB-0239', customer: 'Balarabe Foods', date: 'Sun 25 Oct', time: '12 PM', guests: 30, chef: '—', status: 'Pending' },
  { ref: 'CB-0238', customer: 'Ngozi Eze', date: 'Sun 25 Oct', time: '6 PM', guests: 4, chef: 'Chef Eze', status: 'Assigned' },
];

export function Chefs() {
  const { toast } = useFeedback();
  const [bookings, setBookings] = useState(BOOKINGS);
  return (
    <>
      <PageHeader
        title="Chefs & bookings"
        subtitle="Cook-at-home bookings"
        actions={
          <button className="btn sm" onClick={() => toast('Chef invite sent', 'success')}>
            + Add chef
          </button>
        }
      />
      <div className="a-cols c21">
        <Panel title="Bookings">
          <Table
            rows={bookings}
            cols={[
              { h: 'Ref', r: (b) => <b>{b.ref}</b> },
              { h: 'Customer', r: (b) => b.customer },
              { h: 'Date', r: (b) => `${b.date}, ${b.time}` },
              { h: 'Guests', r: (b) => b.guests },
              { h: 'Chef', r: (b) => b.chef },
              { h: 'Status', r: (b) => <Status>{b.status}</Status> },
              {
                h: '',
                align: 'right',
                r: (b) =>
                  b.chef === '—' ? (
                    <button
                      className="btn outlined sm"
                      onClick={() => {
                        setBookings(bookings.map((x) => (x === b ? { ...x, chef: CHEFS[0].name, status: 'Assigned' } : x)));
                        toast(`${CHEFS[0].name} assigned`, 'success');
                      }}
                    >
                      Assign
                    </button>
                  ) : null,
              },
            ]}
          />
        </Panel>
        <Panel title="Chefs available Sat 24">
          {CHEFS.map((c) => (
            <div key={c.name} className="a-list-item">
              <Avatar name={c.name} size={30} tone="orange" />
              <span>
                <b>{c.name}</b>
                <br />
                <small className="muted">{c.area}</small>
              </span>
            </div>
          ))}
        </Panel>
      </div>
    </>
  );
}
