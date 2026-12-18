import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../../lib/format';
import { useFeedback } from '../../../state/feedback';
import { KV, PageHeader, Panel, Switch, ToggleRow } from '../../../seller/ui';
import { CATEGORIES, GOODS, MARKETS, MEALS, SELLERS, type Market } from '../data';
import { Drawer, F, Facts, Kpi, KpiRow, Modal, ProductThumb, Search, Select, Status, Table, Tabs, Tag, Toolbar } from '../ui';

/* ---------------- Kitchen ---------------- */

const KITCHEN_TABS = ['Kitchen menu', 'Kitchen orders', 'Prep list', 'Settings'];

export function Kitchen() {
  const [tab, setTab] = useState(KITCHEN_TABS[0]);
  const { toast } = useFeedback();
  const [adding, setAdding] = useState(false);

  return (
    <>
      <PageHeader
        title={tab === 'Kitchen menu' ? 'Kitchen menu' : tab === 'Kitchen orders' ? 'Kitchen orders' : tab === 'Prep list' ? 'Prep list' : 'Kitchen settings'}
        subtitle={tab === 'Settings' ? 'Meal times, fees and kitchen locations' : 'Ikeja kitchen · today'}
        actions={
          tab === 'Kitchen menu' ? (
            <>
              <button className="btn outlined sm" onClick={() => toast('Menu copied to tomorrow', 'success')}>
                Copy yesterday’s menu
              </button>
              <button className="btn sm" onClick={() => setAdding(true)}>
                + Add meal
              </button>
            </>
          ) : tab === 'Prep list' ? (
            <button className="btn outlined sm" onClick={() => window.print()}>
              Print prep sheet
            </button>
          ) : tab === 'Settings' ? (
            <button className="btn sm" onClick={() => toast('Kitchen settings saved', 'success')}>
              Save changes
            </button>
          ) : undefined
        }
      />
      <Tabs tabs={KITCHEN_TABS} value={tab} onChange={setTab} />
      {tab === 'Kitchen menu' && <Menu />}
      {tab === 'Kitchen orders' && <KitchenBoard />}
      {tab === 'Prep list' && <Prep />}
      {tab === 'Settings' && <KitchenSettings />}
      {adding && <AddMeal onClose={() => setAdding(false)} />}
    </>
  );
}

function Menu() {
  const { toast } = useFeedback();
  const [day, setDay] = useState('Today');
  const [live, setLive] = useState<Record<string, boolean>>(() => Object.fromEntries(MEALS.map((m) => [m.name, m.status !== 'Draft' && m.status !== 'Sold out'])));
  return (
    <>
      <div className="a-banner">Ordering closes at 11:00 AM for same-day lunch. Items after that are for tomorrow.</div>
      <Toolbar>
        {['Today', 'Sat 24', 'Sun 25'].map((d) => (
          <button key={d} className={`chip ${d === day ? 'on' : ''}`} onClick={() => setDay(d)}>
            {d}
          </button>
        ))}
      </Toolbar>
      <Panel>
        <Table
          rows={MEALS}
          cols={[
            { h: 'Meal', r: (m) => <b>{m.name}</b> },
            { h: 'Category', r: (m) => m.cat },
            { h: 'Price', r: (m) => naira(m.price) },
            { h: 'Portions left / limit', r: (m) => `${m.left} / ${m.limit}` },
            { h: 'Ready by', r: (m) => m.ready },
            { h: 'Status', r: (m) => <Status>{m.status}</Status> },
            {
              h: 'On sale',
              r: (m) => (
                <Switch
                  on={live[m.name]}
                  label={`${m.name} on sale`}
                  onChange={(v) => {
                    setLive({ ...live, [m.name]: v });
                    toast(v ? `${m.name} is on sale` : `${m.name} hidden`);
                  }}
                />
              ),
            },
          ]}
        />
      </Panel>
    </>
  );
}

function AddMeal({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [name, setName] = useState('');
  const [price, setPrice] = useState('');
  const [ready, setReady] = useState('12:30 PM');
  const [meal, setMeal] = useState('Lunch');
  const [limit, setLimit] = useState('30');
  const [extra, setExtra] = useState(true);
  return (
    <Drawer
      title="Add meal"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={() => { toast('Saved as draft'); onClose(); }}>
            Save draft
          </button>
          <button
            className="btn sm"
            disabled={!name.trim() || !(Number(price) > 0)}
            onClick={() => {
              toast(`${name} published`, 'success');
              onClose();
            }}
          >
            Publish meal
          </button>
        </>
      }
    >
      <button className="upload" onClick={() => toast('Photo upload is not connected yet')}>
        <span>📷</span> Upload photo
      </button>
      <F label="Meal name" value={name} onChange={setName} placeholder="Jollof Rice & Chicken" />
      <div className="row2">
        <F label="Price (₦)" type="number" value={price} onChange={setPrice} />
        <F label="Ready by" value={ready} onChange={setReady} />
      </div>
      <F label="Meal time" value={meal} onChange={setMeal} options={['Breakfast', 'Lunch', 'Dinner']} />
      <F label="Portion limit" type="number" value={limit} onChange={setLimit} />
      <ToggleRow label="Extra chicken available" hint="+₦1,200 per portion" on={extra} onChange={setExtra} />
    </Drawer>
  );
}

function KitchenBoard() {
  const cols: [string, [string, string, string][]][] = [
    ['New', [['#K-1045', '2× Jollof Rice & Chicken', 'Due 12:30 PM'], ['#K-1046', '1× Egusi & Pounded Yam', 'Due 1:00 PM']]],
    ['Cooking', [['#K-1042', '3× Jollof Rice & Chicken', 'Started 11:40'], ['#K-1043', '1× Beans & Plantain', 'Started 11:52']]],
    ['Packed', [['#K-1040', '2× Egusi & Pounded Yam', 'Waiting for rider']]],
    ['Out for delivery', [['#K-1038', '1× Fried Rice & Turkey', 'Ibrahim Yusuf'], ['#K-1037', '2× Jollof Rice', 'Seun Adeyanju']]],
  ];
  return (
    <div className="a-board">
      {cols.map(([title, tickets]) => (
        <div key={title}>
          <h4>
            {title}
            <Tag tone="grey">{tickets.length}</Tag>
          </h4>
          {tickets.map(([id, text, note]) => (
            <div className="a-ticket" key={id}>
              <b>{id}</b>
              {text}
              <div className="muted">{note}</div>
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}

function Prep() {
  const [done, setDone] = useState<string[]>(['Rinse long grain rice']);
  const steps = [
    ['Rinse long grain rice', '15 kg'],
    ['Chop tomatoes & peppers', '9 kg'],
    ['Marinate chicken pieces', '60 pcs'],
    ['Peel and slice plantain', '4 kg'],
    ['Portion containers', '120'],
  ];
  return (
    <div className="a-cols c21">
      <Panel title="What to cook">
        <Table
          rows={MEALS.slice(0, 3)}
          cols={[
            { h: 'Meal', r: (m) => <b>{m.name}</b> },
            { h: 'Portions', r: (m) => m.limit - m.left },
            { h: 'Notes', r: () => 'Extra pepper on 2' },
          ]}
        />
      </Panel>
      <Panel title="Ingredients to prep">
        {steps.map(([s, q]) => (
          <label key={s} className="a-chk" style={{ justifyContent: 'space-between' }}>
            <span style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
              <input type="checkbox" checked={done.includes(s)} onChange={(e) => setDone(e.target.checked ? [...done, s] : done.filter((x) => x !== s))} />
              <span style={done.includes(s) ? { textDecoration: 'line-through', color: 'var(--hint)' } : undefined}>{s}</span>
            </span>
            <b>{q}</b>
          </label>
        ))}
      </Panel>
    </div>
  );
}

function KitchenSettings() {
  const [fees, setFees] = useState({ delivery: '1500', min: '3000', cutoff: '11:00 AM' });
  const [on, setOn] = useState({ Breakfast: false, Lunch: true, Dinner: true });
  return (
    <div className="a-cols c21">
      <Panel title="Meal times & cut-offs">
        {(['Breakfast', 'Lunch', 'Dinner'] as const).map((m) => (
          <ToggleRow key={m} label={m} hint={m === 'Breakfast' ? '7–10 AM' : m === 'Lunch' ? '12–3 PM' : '6–9 PM'} on={on[m]} onChange={(v) => setOn({ ...on, [m]: v })} />
        ))}
      </Panel>
      <div className="a-stack">
        <Panel title="Fees & limits">
          <F label="Delivery fee (₦)" type="number" value={fees.delivery} onChange={(v) => setFees({ ...fees, delivery: v })} />
          <F label="Minimum order (₦)" type="number" value={fees.min} onChange={(v) => setFees({ ...fees, min: v })} />
          <F label="Same-day cut-off" value={fees.cutoff} onChange={(v) => setFees({ ...fees, cutoff: v })} />
        </Panel>
        <Panel title="Kitchen locations">
          <Facts rows={[['Ikeja kitchen', <Tag key="a">Live</Tag>], ['Lekki kitchen', <Tag key="b" tone="amber">Coming soon</Tag>]]} />
        </Panel>
      </div>
    </div>
  );
}

/* ---------------- Markets ---------------- */

const MARKET_TABS = ['Areas', 'Markets', 'Delivery fees'];

export function Markets() {
  const navigate = useNavigate();
  const [tab, setTab] = useState('Markets');
  const [adding, setAdding] = useState(false);
  const areas = Array.from(new Set(MARKETS.map((m) => m.area)));

  return (
    <>
      <PageHeader
        title="Markets & locations"
        subtitle={`${MARKETS.length} markets · ${areas.length} areas`}
        actions={
          <>
            <button className="btn outlined sm" onClick={() => setTab('Areas')}>
              Add area
            </button>
            <button className="btn sm" onClick={() => setAdding(true)}>
              + Add market
            </button>
          </>
        }
      />
      <Tabs tabs={MARKET_TABS} value={tab} onChange={setTab} />
      <Panel>
        {tab === 'Areas' && (
          <Table
            rows={areas.map((a) => ({ a, ms: MARKETS.filter((m) => m.area === a) }))}
            cols={[
              { h: 'Area', r: (r) => <b>{r.a}</b> },
              { h: 'City', r: (r) => r.ms[0].city },
              { h: 'Markets', r: (r) => r.ms.length },
              { h: 'Sellers', r: (r) => r.ms.reduce((s, m) => s + m.sellers, 0) },
              { h: 'Status', r: (r) => <Status>{r.ms.some((m) => m.status === 'Live') ? 'Live' : 'Coming soon'}</Status> },
            ]}
          />
        )}
        {tab === 'Markets' && (
          <Table
            rows={MARKETS}
            onRow={(m) => navigate(`/admin/markets/${m.id}`)}
            cols={[
              { h: 'Market', r: (m) => <b>{m.name}</b> },
              { h: 'City', r: (m) => m.city },
              { h: 'Sellers', r: (m) => m.sellers },
              { h: 'Goods', r: (m) => m.goods },
              { h: 'Delivery fee', r: (m) => (m.fee ? naira(m.fee) : '—') },
              { h: 'Status', r: (m) => <Status>{m.status}</Status> },
            ]}
          />
        )}
        {tab === 'Delivery fees' && (
          <Table
            rows={MARKETS.filter((m) => m.fee)}
            cols={[
              { h: 'Market', r: (m) => <b>{m.name}</b> },
              { h: 'Base fee', r: (m) => naira(m.fee) },
              { h: 'Per extra km', r: () => naira(150) },
              { h: 'Free over', r: () => naira(25000) },
            ]}
          />
        )}
      </Panel>
      {adding && <AddMarket onClose={() => setAdding(false)} />}
    </>
  );
}

function AddMarket({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [name, setName] = useState('');
  const [city, setCity] = useState('Lagos');
  const [open, setOpen] = useState('7:00 AM');
  const [close, setClose] = useState('7:00 PM');
  const [fee, setFee] = useState('1500');
  const [visible, setVisible] = useState(true);
  return (
    <Drawer
      title="Add market"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={() => { toast('Saved as draft'); onClose(); }}>
            Save draft
          </button>
          <button
            className="btn sm"
            disabled={!name.trim()}
            onClick={() => {
              toast(`${name} added`, 'success');
              onClose();
            }}
          >
            Add market
          </button>
        </>
      }
    >
      <F label="Market name" value={name} onChange={setName} placeholder="Ikeja Central Market" />
      <F label="City" value={city} onChange={setCity} options={['Lagos', 'Abuja', 'Ibadan']} />
      <div className="row2">
        <F label="Opens" value={open} onChange={setOpen} />
        <F label="Closes" value={close} onChange={setClose} />
      </div>
      <F label="Delivery fee (₦)" type="number" value={fee} onChange={setFee} />
      <ToggleRow label="Show to customers" on={visible} onChange={setVisible} />
    </Drawer>
  );
}

export function MarketDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const m: Market = MARKETS.find((x) => x.id === id) ?? MARKETS[0];
  const [offline, setOffline] = useState(false);
  const [paused, setPaused] = useState(false);
  const [reason, setReason] = useState('Temporary closure');
  const [visible, setVisible] = useState(true);

  const status = paused ? 'Offline' : m.status;
  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/markets')}
        title={m.name}
        subtitle={`${m.city} · ${m.area}`}
        actions={
          <>
            <button
              className="btn outlined sm red-o"
              onClick={() => (paused ? (setPaused(false), toast(`${m.name} is back online`, 'success')) : setOffline(true))}
            >
              {paused ? 'Bring online' : 'Take offline'}
            </button>
            <button className="btn sm" onClick={() => toast('Market details saved', 'success')}>
              Edit
            </button>
          </>
        }
      />
      <div style={{ marginBottom: 14 }}>
        <Status>{status}</Status>
      </div>
      <div className="a-cols c21">
        <Panel title="Goods in this market" action="Add goods" onAction={() => navigate('/admin/goods')}>
          <Table
            rows={GOODS.slice(0, 4)}
            cols={[
              { h: 'Item', r: (g) => <span className="cellname"><ProductThumb emoji={g.emoji} /><b>{g.name}</b></span> },
              { h: 'Retail', r: (g) => naira(g.retail) },
              { h: 'Wholesale', r: (g) => (g.wholesale ? naira(g.wholesale) : '—') },
              { h: 'Stock', r: (g) => <Status>{g.stock}</Status> },
            ]}
          />
        </Panel>
        <div className="a-stack">
          <Panel title="Overview">
            <Facts rows={[['Area', m.area], ['Hours', '7 am – 7 pm'], ['Sellers', m.sellers], ['Goods', m.goods], ['Delivery fee', naira(m.fee)]]} />
          </Panel>
          <Panel title="Visible to customers">
            <ToggleRow label="Show this market in the app" on={visible && !paused} onChange={setVisible} />
          </Panel>
        </div>
      </div>
      {offline && (
        <Modal
          title={`Take ${m.name} offline?`}
          onClose={() => setOffline(false)}
          actions={
            <>
              <button className="btn outlined sm" onClick={() => setOffline(false)}>
                Cancel
              </button>
              <button
                className="btn sm red-o"
                onClick={() => {
                  setPaused(true);
                  setOffline(false);
                  toast(`${m.name} is offline`);
                }}
              >
                Take offline
              </button>
            </>
          }
        >
          <div className="a-banner">12 open orders will be affected. Sellers and customers are notified.</div>
          <F label="Reason" value={reason} onChange={setReason} options={['Temporary closure', 'Public holiday', 'Safety issue', 'Other']} />
        </Modal>
      )}
    </>
  );
}

/* ---------------- Goods ---------------- */

const GOODS_TABS = ['Goods catalogue', 'Categories', 'Stock & prices'];

export function Goods() {
  const [tab, setTab] = useState(GOODS_TABS[0]);
  const [adding, setAdding] = useState(false);
  const { toast } = useFeedback();

  return (
    <>
      <PageHeader
        title={tab === 'Goods catalogue' ? 'Goods catalogue' : tab}
        subtitle={tab === 'Stock & prices' ? 'Update stock and prices by market' : `${GOODS.length} goods across 6 markets`}
        actions={
          tab === 'Categories' ? (
            <button className="btn sm" onClick={() => toast('Category added', 'success')}>
              + Add category
            </button>
          ) : tab === 'Stock & prices' ? (
            <>
              <button className="btn outlined sm" onClick={() => toast('Import started', 'success')}>
                Import
              </button>
              <button className="btn sm" onClick={() => toast('Changes saved', 'success')}>
                Save changes
              </button>
            </>
          ) : (
            <>
              <button className="btn outlined sm" onClick={() => toast('Import started', 'success')}>
                Import
              </button>
              <button className="btn sm" onClick={() => setAdding(true)}>
                + Add goods
              </button>
            </>
          )
        }
      />
      <Tabs tabs={GOODS_TABS} value={tab} onChange={setTab} />
      {tab === 'Goods catalogue' && <Catalogue />}
      {tab === 'Categories' && <Categories />}
      {tab === 'Stock & prices' && <StockPrices />}
      {adding && <AddGoods onClose={() => setAdding(false)} />}
    </>
  );
}

function Catalogue() {
  const [q, setQ] = useState('');
  const [cat, setCat] = useState('Category');
  const [filter, setFilter] = useState('All');
  const rows = GOODS.filter(
    (g) =>
      (!q || g.name.toLowerCase().includes(q.toLowerCase())) &&
      (cat === 'Category' || g.category === cat) &&
      (filter === 'All' || g.status === filter || g.stock === filter),
  );
  return (
    <>
      <Toolbar>
        <Search value={q} onChange={setQ} placeholder="Search goods" />
        <Select label="Category" value={cat} onChange={setCat} options={['Category', ...Array.from(new Set(GOODS.map((g) => g.category)))]} />
        {['All', 'Live', 'Draft', 'Out of stock'].map((f) => (
          <button key={f} className={`chip ${f === filter ? 'on' : ''}`} onClick={() => setFilter(f)}>
            {f}
          </button>
        ))}
      </Toolbar>
      <Panel>
        <Table
          rows={rows}
          empty="No goods match."
          cols={[
            { h: 'Item', r: (g) => <span className="cellname"><ProductThumb emoji={g.emoji} /><span><b>{g.name}</b><small>{g.category}</small></span></span> },
            { h: 'Units', r: (g) => g.units },
            { h: 'Retail price', r: (g) => naira(g.retail) },
            { h: 'Wholesale', r: (g) => (g.wholesale ? naira(g.wholesale) : '—') },
            { h: 'Stock', r: (g) => <Status>{g.stock}</Status> },
            { h: 'Status', r: (g) => <Status>{g.status}</Status> },
          ]}
        />
      </Panel>
    </>
  );
}

function Categories() {
  const [on, setOn] = useState<Record<string, boolean>>(() => Object.fromEntries(CATEGORIES.map((c) => [c.name, c.on])));
  return (
    <Panel>
      <Table
        rows={CATEGORIES}
        cols={[
          { h: 'Category', r: (c) => <span className="cellname"><ProductThumb emoji={c.emoji} /><span><b>{c.name}</b><small>{c.sub}</small></span></span> },
          { h: 'Goods', r: (c) => c.goods },
          { h: 'Markets', r: (c) => c.markets },
          { h: 'Visible', r: (c) => <Switch on={on[c.name]} label={`${c.name} visible`} onChange={(v) => setOn({ ...on, [c.name]: v })} /> },
        ]}
      />
    </Panel>
  );
}

function StockPrices() {
  const [market, setMarket] = useState('Ikeja Central');
  const [rows, setRows] = useState(GOODS.slice(0, 4).map((g) => ({ ...g, r: String(g.retail), w: g.wholesale ? String(g.wholesale) : '', s: g.stock === 'Out of stock' ? '0' : g.stock === 'Low stock' ? '8' : '120' })));
  return (
    <>
      <Toolbar>
        <Select label="Market" value={market} onChange={setMarket} options={['Ikeja Central', 'Yaba', 'Mile 12']} />
      </Toolbar>
      <Panel>
        <Table
          rows={rows}
          cols={[
            { h: 'Item', r: (g) => <span className="cellname"><ProductThumb emoji={g.emoji} /><b>{g.name}</b></span> },
            { h: 'Retail price', r: (g) => <input className="a-select" style={{ width: 110 }} value={g.r} aria-label={`${g.name} retail price`} onChange={(e) => setRows(rows.map((x) => (x === g ? { ...x, r: e.target.value } : x)))} /> },
            { h: 'Wholesale', r: (g) => <input className="a-select" style={{ width: 110 }} value={g.w} placeholder="—" aria-label={`${g.name} wholesale price`} onChange={(e) => setRows(rows.map((x) => (x === g ? { ...x, w: e.target.value } : x)))} /> },
            { h: 'Stock', r: (g) => <input className="a-select" style={{ width: 80 }} value={g.s} aria-label={`${g.name} stock`} onChange={(e) => setRows(rows.map((x) => (x === g ? { ...x, s: e.target.value } : x)))} /> },
            { h: 'Status', r: (g) => <Status>{Number(g.s) === 0 ? 'Out of stock' : Number(g.s) < 10 ? 'Low stock' : 'In stock'}</Status> },
          ]}
        />
      </Panel>
    </>
  );
}

function AddGoods({ onClose }: { onClose: () => void }) {
  const { toast } = useFeedback();
  const [name, setName] = useState('');
  const [category, setCategory] = useState('Vegetables');
  const [unit, setUnit] = useState('Kg');
  const [retail, setRetail] = useState('');
  const [wholesale, setWholesale] = useState(false);
  const [bag, setBag] = useState('');
  return (
    <Drawer
      title="Add goods"
      onClose={onClose}
      actions={
        <>
          <button className="btn outlined sm" onClick={() => { toast('Saved as draft'); onClose(); }}>
            Save draft
          </button>
          <button
            className="btn sm"
            disabled={!name.trim() || !(Number(retail) > 0)}
            onClick={() => {
              toast(`${name} published`, 'success');
              onClose();
            }}
          >
            Publish
          </button>
        </>
      }
    >
      <button className="upload" onClick={() => toast('Photo upload is not connected yet')}>
        <span>📷</span> Upload photo
      </button>
      <F label="Name" value={name} onChange={setName} placeholder="Fresh Roma tomatoes" />
      <div className="row2">
        <F label="Category" value={category} onChange={setCategory} options={CATEGORIES.map((c) => c.name)} />
        <F label="Unit" value={unit} onChange={setUnit} options={['Kg', 'Basket', 'Bag', 'Crate', 'Bunch']} />
      </div>
      <F label="Retail price (₦)" type="number" value={retail} onChange={setRetail} />
      <ToggleRow label="Available for wholesale" on={wholesale} onChange={setWholesale} />
      {wholesale && <F label="Wholesale price per bag (₦)" type="number" value={bag} onChange={setBag} />}
    </Drawer>
  );
}

/* ---------------- Sellers ---------------- */

export function Sellers() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [inviting, setInviting] = useState(false);
  const [email, setEmail] = useState('');
  return (
    <>
      <PageHeader
        title="Sellers"
        subtitle={`${SELLERS.length} sellers`}
        actions={
          <button className="btn sm" onClick={() => setInviting(true)}>
            + Invite seller
          </button>
        }
      />
      <div className="a-banner">Sellers can’t receive orders until they’re approved. Review pending sellers first.</div>
      <Panel>
        <Table
          rows={SELLERS}
          onRow={(s) => navigate(`/admin/sellers/${s.id}`)}
          cols={[
            { h: 'Seller', r: (s) => <b>{s.name}</b> },
            { h: 'Market', r: (s) => s.market },
            { h: 'Goods', r: (s) => s.goods },
            { h: 'Orders', r: (s) => s.orders },
            { h: 'Rating', r: (s) => `★ ${s.rating}` },
            { h: 'Payout', r: (s) => (s.payout ? naira(s.payout) : '—') },
            { h: 'Status', r: (s) => <Status>{s.status}</Status> },
          ]}
        />
      </Panel>
      {inviting && (
        <Modal
          title="Invite a seller"
          subtitle="They’ll get an email to set up their stall."
          onClose={() => setInviting(false)}
          actions={
            <>
              <button className="btn outlined sm" onClick={() => setInviting(false)}>
                Cancel
              </button>
              <button
                className="btn sm"
                disabled={!email.includes('@')}
                onClick={() => {
                  toast(`Invite sent to ${email}`, 'success');
                  setInviting(false);
                  setEmail('');
                }}
              >
                Send invite
              </button>
            </>
          }
        >
          <F label="Email" type="email" value={email} onChange={setEmail} />
        </Modal>
      )}
    </>
  );
}

export function SellerDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const s = SELLERS.find((x) => x.id === id) ?? SELLERS[0];
  const [status, setStatus] = useState(s.status);
  return (
    <>
      <PageHeader
        onBack={() => navigate('/admin/sellers')}
        title={s.name}
        subtitle={`${s.market} · joined Feb 2025`}
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Message sent', 'success')}>
              Message
            </button>
            {status !== 'Active' && (
              <button className="btn sm" onClick={() => { setStatus('Active'); toast(`${s.name} approved`, 'success'); }}>
                Approve
              </button>
            )}
          </>
        }
      />
      <div style={{ marginBottom: 14 }}>
        <Status>{status}</Status>
      </div>
      <KpiRow>
        <Kpi label="Orders" value={String(s.orders)} change="+9%" />
        <Kpi label="Rating" value={String(s.rating)} change="400 reviews" tone="amber" />
        <Kpi label="Payout to date" value={naira(s.payout)} change="Paid" />
        <Kpi label="Active goods" value={String(s.goods)} change="3 low stock" tone="red" />
      </KpiRow>
      <div className="a-cols c21">
        <Panel title="Top goods">
          <Table
            rows={GOODS.slice(0, 3)}
            cols={[
              { h: 'Item', r: (g) => <span className="cellname"><ProductThumb emoji={g.emoji} /><b>{g.name}</b></span> },
              { h: 'Sold', r: () => '120' },
              { h: 'Stock', r: (g) => <Status>{g.stock}</Status> },
              { h: 'Price', r: (g) => naira(g.retail) },
            ]}
          />
        </Panel>
        <Panel title="Contact">
          <Facts rows={[['Owner', 'Titilayo Adebayo'], ['Phone', '0805 123 9988'], ['Market', s.market], ['Joined', 'Feb 2025']]} />
          <hr />
          <KV label="Commission" value="5%" />
        </Panel>
      </div>
    </>
  );
}
