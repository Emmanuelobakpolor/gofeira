import { useState } from 'react';
import { Navigate, useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../lib/format';
import { Btn, DataGrid, Note, PageHeader, Panel, Pill, Stat, Stats, Two } from '../ui';
import { useFeedback } from '../../state/feedback';

interface Market {
  name: string;
  area: string;
  stalls: number;
  image: string;
  open: boolean;
}

const MARKETS: Market[] = [
  { name: 'Mile 12 Market', area: 'Ketu', stalls: 340, image: '/img/market.webp', open: true },
  { name: 'Balogun Market', area: 'Lagos Island', stalls: 520, image: '/img/bulk.webp', open: true },
  { name: 'Oyingbo Market', area: 'Ebute Metta', stalls: 280, image: '/img/delivered.webp', open: true },
  { name: 'Ikeja Market', area: 'Ikeja', stalls: 190, image: '/img/market.webp', open: true },
  { name: 'Ketu Market', area: 'Ketu', stalls: 160, image: '/img/bulk.webp', open: false },
  { name: 'Ajah Market', area: 'Ajah', stalls: 120, image: '/img/delivered.webp', open: true },
];

interface Rival {
  name: string;
  price: number;
  rating: number;
  delivery: string;
  stock: string;
}

const RIVALS: Rival[] = [
  { name: 'Mama T’s Fresh Produce (you)', price: 14000, rating: 4.9, delivery: '45 min', stock: '4 crates' },
  { name: 'Adaeze Farms', price: 13200, rating: 4.7, delivery: '55 min', stock: '18 crates' },
  { name: 'Baba Sule Stores', price: 14800, rating: 4.5, delivery: '40 min', stock: '9 crates' },
  { name: 'Green Basket Ltd', price: 13600, rating: 4.8, delivery: '60 min', stock: '25 crates' },
];

/** "Good food starts in your local markets". */
export default function Markets() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const q = query.toLowerCase();
  const shown = MARKETS.filter((m) => m.name.toLowerCase().includes(q) || m.area.toLowerCase().includes(q));

  return (
    <>
      <PageHeader
        title="Good food starts in your local markets"
        subtitle="See where Gofeira buyers are shopping and how you compare."
      />
      <input
        className="search"
        placeholder="Search markets or areas"
        aria-label="Search markets"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
      />
      {shown.length === 0 && <div className="empty">No markets match</div>}
      <div className="cards">
        {shown.map((m) => (
          <button
            key={m.name}
            className="mcard"
            onClick={() => navigate(`/seller/markets/${encodeURIComponent(m.name)}`)}
          >
            <img src={m.image} alt="" />
            <div className="b">
              <div>
                <b>{m.name}</b>
                <Pill tone={m.open ? 'green' : 'grey'}>{m.open ? 'Open' : 'Closed'}</Pill>
              </div>
              <span>
                {m.area} · {m.stalls} stalls on Gofeira
              </span>
            </div>
          </button>
        ))}
      </div>
    </>
  );
}

/** One market: its stalls and what is sold there. */
export function MarketDetail() {
  const { name = '' } = useParams();
  const navigate = useNavigate();
  const market = MARKETS.find((m) => m.name === decodeURIComponent(name));
  if (!market) return <Navigate to="/seller/markets" replace />;

  return (
    <>
      <PageHeader
        title={market.name}
        subtitle={`${market.area} · ${market.stalls} stalls on Gofeira`}
        onBack={() => navigate('/seller/markets')}
      />
      <img className="banner-img" src={market.image} alt="" />
      <Two
        main={
          <Panel
            title="Fresh tomatoes at this market"
            action="Compare prices"
            onAction={() => navigate('/seller/markets/compare')}
          >
            <DataGrid
              rows={RIVALS}
              columns={[
                { header: 'Stall', cell: (r) => <b>{r.name}</b> },
                { header: 'Price / crate', cell: (r) => naira(r.price) },
                { header: 'Rating', cell: (r) => `${r.rating} ★` },
                { header: 'Stock', cell: (r) => <span className="muted">{r.stock}</span> },
              ]}
            />
          </Panel>
        }
        side={
          <>
            <Panel title="Sold here">
              <div className="chips">
                {['Tomatoes', 'Peppers', 'Onions', 'Yams', 'Grains', 'Palm oil'].map((c) => (
                  <Pill key={c} tone="grey">
                    {c}
                  </Pill>
                ))}
              </div>
            </Panel>
            <Note title="Peak time">
              Saturday mornings are busiest. Buyers order most between 7 and 10 am.
            </Note>
          </>
        }
      />
    </>
  );
}

/** "Compare Roma tomatoes, fairly": your price against nearby stalls. */
export function Compare() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const avg = Math.floor(RIVALS.reduce((s, r) => s + r.price, 0) / RIVALS.length);
  const mine = RIVALS[0].price;
  const diff = mine - avg;
  const cheapest = RIVALS.reduce((a, b) => (a.price <= b.price ? a : b));

  return (
    <>
      <PageHeader
        title="Compare Roma tomatoes, fairly"
        subtitle="Your price against other stalls at Mile 12 Market."
        onBack={() => navigate(-1)}
      />
      <Stats>
        <Stat label="Your price" value={naira(mine)} note="per crate" />
        <Stat label="Market average" value={naira(avg)} note="per crate" />
        <Stat
          label={diff > 0 ? 'Above average' : 'Below average'}
          value={naira(Math.abs(diff))}
          note="per crate"
        />
        <Stat label="Lowest" value={naira(cheapest.price)} note={cheapest.name} />
      </Stats>
      <div className="gap16" />
      <Panel title="Side by side">
        <DataGrid
          rows={RIVALS}
          columns={[
            { header: 'Stall', cell: (r) => <b>{r.name}</b> },
            {
              header: 'Price',
              cell: (r) => (
                <b style={{ color: r.price === cheapest.price ? 'var(--primary)' : undefined }}>
                  {naira(r.price)}
                </b>
              ),
            },
            { header: 'Rating', cell: (r) => `${r.rating} ★` },
            { header: 'Delivery', cell: (r) => <span className="muted">{r.delivery}</span> },
            { header: 'Stock', cell: (r) => <span className="muted">{r.stock}</span> },
          ]}
        />
      </Panel>
      <div className="gap16" />
      <Note title="What this means">
        {diff > 0
          ? `You’re ${naira(diff)} above average but have the highest rating, which buyers pay for. Matching the average could win more orders.`
          : 'You’re priced at or below the market average.'}
      </Note>
      <div className="gap16" />
      <Btn
        onClick={() => {
          toast('Opening your tomatoes listing');
          navigate('/seller/inventory/p1');
        }}
      >
        Update my price
      </Btn>
    </>
  );
}
