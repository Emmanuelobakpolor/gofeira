import { naira } from '../../lib/format';
import { useSeller } from '../../state/seller';
import { KV, Note, PageHeader, Panel, Stat, Stats, Two } from '../ui';

const MONTHS: [string, number][] = [
  ['Jun', 410000], ['Jul', 520000], ['Aug', 480000],
  ['Sep', 610000], ['Oct', 720000], ['Nov', 887000],
];

const TOP: [string, number, number][] = [
  ['Fresh tomatoes', 42, 0.9],
  ['Onions', 31, 0.66],
  ['Red peppers', 24, 0.51],
  ['Yam tubers', 12, 0.26],
];

const REVIEWS: [string, number, string][] = [
  ['Tade B.', 5, 'Tomatoes were firm and perfectly ripe. Will order again.'],
  ['Ngozi E.', 5, 'Packed well and arrived on time.'],
  ['Samuel O.', 4, 'Good peppers, a few were small.'],
];

/** "What's working in your retail". */
export default function Analytics() {
  const seller = useSeller();
  const max = Math.max(...MONTHS.map(([, v]) => v));

  return (
    <>
      <PageHeader
        title={`${seller.firstName}, here’s what’s working in your retail`}
        subtitle={`Last 6 months at ${seller.profile.businessName}.`}
      />
      <Stats>
        <Stat label="Revenue (Nov)" value="₦887,000" note="+23% vs Oct" />
        <Stat label="Orders" value="36" note="+6 vs Oct" />
        <Stat label="Repeat buyers" value="47%" note="came back this month" />
        <Stat label="Rating" value="4.9" note="from 675 reviews" />
      </Stats>
      <div className="gap16" />
      <Two
        main={
          <>
            <Panel title="Revenue by month">
              <div className="bars">
                {MONTHS.map(([m, v]) => (
                  <div className="b" key={m}>
                    {Math.round(v / 1000)}k
                    <i className={v === max ? 'top' : ''} style={{ height: `${(130 * v) / max}px` }} />
                    <em>{m}</em>
                  </div>
                ))}
              </div>
            </Panel>
            <Panel title="Best sellers">
              {TOP.map(([name, sold, share]) => (
                <div className="line" key={name}>
                  <span className="name" style={{ flex: 'none', width: 120, fontSize: 13 }}>
                    {name}
                  </span>
                  <div className="progress">
                    <i style={{ width: `${share * 100}%` }} />
                  </div>
                  <span className="muted" style={{ width: 64, textAlign: 'right', fontSize: 12 }}>
                    {sold} sold
                  </span>
                </div>
              ))}
            </Panel>
          </>
        }
        side={
          <>
            <Note title="Insight">
              Tomatoes sell out by noon on Saturdays. Restock Friday evening to catch the rush.
            </Note>
            <Panel title="Recent reviews">
              {REVIEWS.map(([who, stars, text], i) => (
                <div key={who}>
                  {i > 0 && <hr />}
                  <div className="review">
                    <div className="rh">
                      <span>{who}</span>
                      <span className="stars">{'★'.repeat(stars)}</span>
                    </div>
                    <p>{text}</p>
                  </div>
                </div>
              ))}
            </Panel>
            <Panel title="Average order">
              <KV label="This month" value={naira(24640)} total />
            </Panel>
          </>
        }
      />
    </>
  );
}
