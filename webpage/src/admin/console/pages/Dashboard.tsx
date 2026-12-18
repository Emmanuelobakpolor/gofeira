import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { naira } from '../../../lib/format';
import { useFeedback } from '../../../state/feedback';
import { PageHeader, Panel } from '../../../seller/ui';
import { ORDERS } from '../data';
import { Kpi, KpiRow, LineChart, Meter, Status, Table, Tag } from '../ui';

const RANGES: Record<string, { values: number[]; labels: string[] }> = {
  '7D': { values: [128, 142, 135, 160, 151, 172, 184], labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] },
  '30D': { values: [96, 110, 124, 118, 140, 152, 184], labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'Now'] },
  '90D': { values: [70, 88, 99, 120, 132, 160, 184], labels: ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', 'Now'] },
};

export default function Dashboard() {
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [range, setRange] = useState('7D');
  const chart = RANGES[range];

  return (
    <>
      <PageHeader
        title="Dashboard"
        subtitle="Today, Fri 16 Oct · All cities"
        actions={
          <>
            <button className="btn outlined sm" onClick={() => toast('Showing the last 7 days')}>
              Last 7 days
            </button>
            <button className="btn outlined sm" onClick={() => toast('Export started. You’ll get an email.', 'success')}>
              Export
            </button>
          </>
        }
      />
      <KpiRow>
        <Kpi label="Orders today" value="184" change="+12%" />
        <Kpi label="Revenue today" value="₦3.84M" change="+8%" />
        <Kpi label="Active users" value="1,260" change="+5%" />
        <Kpi label="Delivery issues" value="7" change="Attention" tone="amber" />
      </KpiRow>

      <div className="a-cols c32">
        <Panel
          title="Orders"
          action={undefined}
        >
          <div className="a-toolbar" style={{ marginTop: -34, justifyContent: 'flex-end' }}>
            {Object.keys(RANGES).map((r) => (
              <button key={r} className={`chip ${r === range ? 'on' : ''}`} onClick={() => setRange(r)}>
                {r}
              </button>
            ))}
          </div>
          <LineChart values={chart.values} labels={chart.labels} />
        </Panel>
        <Panel title="Where orders come from">
          <div className="a-split">
            <i style={{ width: '77%' }} />
            <i style={{ width: '23%' }} />
          </div>
          <div className="a-toolbar" style={{ fontSize: 12, marginBottom: 8 }}>
            <span>● Retail 77%</span>
            <span style={{ color: 'var(--brand-orange)' }}>● Wholesale 23%</span>
          </div>
          <h4 style={{ fontSize: 11, color: 'var(--hint)', margin: '12px 0 4px' }}>TOP MARKETS TODAY</h4>
          <Meter label="Ikeja Central" value="64" pct={90} />
          <Meter label="Yaba" value="51" pct={72} />
          <Meter label="Mile 12" value="38" pct={54} />
        </Panel>
      </div>

      <div className="a-cols c21 gap16">
        <Panel title="Needs attention">
          <div className="a-stack" style={{ gap: 10 }}>
            {[
              ['3 orders waiting for a rider', 'Assign', 'amber', '/admin/delivery'],
              ['2 wholesale applications to review', 'Review', 'blue', '/admin/wholesale'],
              ['1 dispute open for over 24 hours', 'Open', 'red', '/admin/disputes'],
            ].map(([text, tag, tone, to]) => (
              <button
                key={text}
                className="a-list-item"
                style={{ justifyContent: 'space-between' }}
                onClick={() => navigate(to)}
              >
                <span>{text}</span>
                <Tag tone={tone as 'amber'}>{tag}</Tag>
              </button>
            ))}
          </div>
        </Panel>
        <Panel title="Recent orders" action="View all" onAction={() => navigate('/admin/orders')}>
          <Table
            rows={ORDERS.slice(0, 4)}
            onRow={(o) => navigate(`/admin/orders/${o.id}`)}
            cols={[
              { h: 'Order', r: (o) => <span className="link-cell">#{o.id}</span> },
              { h: 'Customer', r: (o) => o.customer },
              { h: 'Mode', r: (o) => <Tag tone={o.mode === 'Retail' ? 'blue' : 'amber'}>{o.mode}</Tag> },
              { h: 'Total', r: (o) => naira(o.total) },
              { h: 'Status', r: (o) => <Status>{o.status}</Status> },
            ]}
          />
        </Panel>
      </div>
    </>
  );
}
