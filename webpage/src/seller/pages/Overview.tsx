import { useNavigate } from 'react-router-dom';
import { naira } from '../../lib/format';
import { useSeller } from '../../state/seller';
import { orderStatusLabel } from '../../state/types';
import { Note, orderTone, Panel, Pill, Stat, Stats, Two } from '../ui';

const WEEK: [string, number][] = [
  ['Mon', 42000], ['Tue', 58000], ['Wed', 36000], ['Thu', 71000],
  ['Fri', 64000], ['Sat', 88000], ['Sun', 52000],
];

export default function Overview() {
  const seller = useSeller();
  const navigate = useNavigate();
  const max = Math.max(...WEEK.map(([, v]) => v));
  const low = seller.products.filter((p) => p.stock > 0 && p.stock <= 5 || p.stock === 0);
  const recent = seller.orders.slice(0, 4);
  const need = seller.ordersNeedingAction;

  return (
    <>
      <div className="page-head">
        <div className="t">
          <h1>Good morning, {seller.firstName}</h1>
          <p>
            {seller.profile.businessName} · {seller.profile.market}
          </p>
        </div>
      </div>

      {need > 0 && (
        <>
          <Note amber title={`${need} ${need === 1 ? 'order needs' : 'orders need'} action`}>
            Accept new orders within 10 minutes so buyers aren’t kept waiting.
          </Note>
          <div className="gap16" />
        </>
      )}

      <Stats>
        <Stat label="Today’s sales" value="₦96,500" note="+12% vs yesterday" />
        <Stat label="Orders today" value="14" note={`${need} need action`} />
        <Stat label="Pending payout" value="₦412,000" note="Pays out Friday" />
        <Stat label="Rating" value="4.9" note="from 675 reviews" />
      </Stats>

      <div className="gap16" />
      <Two
        main={
          <Panel title="Sales this week" action={naira(WEEK.reduce((s, [, v]) => s + v, 0))}>
            <div className="bars" style={{ height: 180 }}>
              {WEEK.map(([day, v]) => (
                <div className="b" key={day}>
                  {Math.round(v / 1000)}k
                  <i className={v === max ? 'top' : ''} style={{ height: `${(120 * v) / max}px` }} />
                  <em>{day}</em>
                </div>
              ))}
            </div>
          </Panel>
        }
        side={
          <Panel title="Running low" action="View inventory" onAction={() => navigate('/seller/inventory')}>
            {low.length === 0 && <div className="empty">Stock looks healthy</div>}
            {low.map((p) => (
              <div className="line" key={p.id}>
                <span>⚠</span>
                <span className="name" style={{ fontSize: 13 }}>
                  {p.name}
                </span>
                <span className="muted">{p.stock === 0 ? 'Out of stock' : `${p.stock} ${p.unit}s left`}</span>
              </div>
            ))}
          </Panel>
        }
      />

      <div className="gap16" />
      <Panel title="Recent orders" action="View all" onAction={() => navigate('/seller/orders')}>
        {recent.map((o) => (
          <div
            className="line"
            key={o.id}
            style={{ cursor: 'pointer' }}
            onClick={() => navigate(`/seller/orders/${encodeURIComponent(o.id)}`)}
          >
            <div style={{ flex: 2 }}>
              <div className="bold">{o.buyer}</div>
              <div className="muted" style={{ fontSize: 11 }}>
                {o.id} · {o.lines.map((l) => `${l.quantity} ${l.name}`).join(', ')}
              </div>
            </div>
            <span className="bold">{naira(o.lines.reduce((s, l) => s + l.price, 0))}</span>
            <Pill tone={orderTone(o.status)}>{orderStatusLabel[o.status]}</Pill>
          </div>
        ))}
      </Panel>
    </>
  );
}
