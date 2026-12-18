import { useFeedback } from '../../../state/feedback';
import { naira } from '../../../lib/format';
import { PageHeader, Panel } from '../../../seller/ui';
import { Meter, Table } from '../ui';

const WEEKS = [
  { label: 'Wk 1', v: 3.1 },
  { label: 'Wk 2', v: 3.6 },
  { label: 'Wk 3', v: 3.9 },
  { label: 'Wk 4', v: 4.6, hl: true },
];

const AREAS = [
  { area: 'Ikeja', orders: 4210, revenue: 31200000, avg: 7410, repeat: '62%' },
  { area: 'Yaba', orders: 3180, revenue: 22800000, avg: 7170, repeat: '58%' },
  { area: 'Surulere', orders: 2640, revenue: 17900000, avg: 6780, repeat: '54%' },
  { area: 'Mile 12', orders: 1990, revenue: 21400000, avg: 10750, repeat: '49%' },
  { area: 'Wuse', orders: 1420, revenue: 11300000, avg: 7960, repeat: '45%' },
];

export default function Reports() {
  const { toast } = useFeedback();
  return (
    <>
      <PageHeader
        title="Reports"
        subtitle="Last 4 weeks · All cities"
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Showing the last 30 days')}>
              Last 30 days
            </button>
            <button className="btn sm" onClick={() => toast('Report export started', 'success')}>
              Export
            </button>
          </>
        }
      />
      <div className="a-cols c32">
        <Panel title="Revenue by week (₦M)">
          <div className="a-bars">
            {WEEKS.map((w) => (
              <div key={w.label}>
                <b style={{ color: 'var(--text)' }}>₦{w.v}M</b>
                <i className={w.hl ? 'hl' : ''} style={{ height: `${(w.v / 5) * 100}%` }} />
                {w.label}
              </div>
            ))}
          </div>
        </Panel>
        <Panel title="Service outlets">
          <Meter label="Delivery" value="68%" pct={68} />
          <Meter label="Cleaning" value="47%" pct={47} />
          <Meter label="Cook" value="21%" pct={21} />
          <Meter label="Freight" value="12%" pct={12} tone="orange" />
          <Meter label="Cook & prep" value="9%" pct={9} />
        </Panel>
      </div>
      <div className="gap16" />
      <Panel title="Orders by area">
        <Table
          rows={AREAS}
          cols={[
            { h: 'Area', r: (a) => <b>{a.area}</b> },
            { h: 'Orders', r: (a) => a.orders.toLocaleString() },
            { h: 'Revenue', r: (a) => naira(a.revenue) },
            { h: 'Avg order', r: (a) => naira(a.avg) },
            { h: 'Repeat customers', r: (a) => a.repeat },
          ]}
        />
      </Panel>
    </>
  );
}
