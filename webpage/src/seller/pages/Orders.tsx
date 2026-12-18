import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { naira } from '../../lib/format';
import { useSeller } from '../../state/seller';
import { orderStatusLabel, subtotal } from '../../state/types';
import { DataGrid, Filters, Note, orderTone, PageHeader, Panel, Pill } from '../ui';

const FILTERS = ['All', 'New', 'Preparing', 'Ready', 'Delivered'];

export default function Orders() {
  const seller = useSeller();
  const navigate = useNavigate();
  const [filter, setFilter] = useState('All');
  const rows = seller.orders.filter((o) => filter === 'All' || orderStatusLabel[o.status] === filter);
  const need = seller.ordersNeedingAction;

  return (
    <>
      <PageHeader title="Your orders" subtitle="Accept, prepare and hand over orders from your stall." />
      {need > 0 && (
        <>
          <Note amber title={`${need} new ${need === 1 ? 'order needs' : 'orders need'} action`}>
            Accept within 10 minutes so buyers aren’t kept waiting.
          </Note>
          <div className="gap16" />
        </>
      )}
      <Filters options={FILTERS} value={filter} onChange={setFilter} />
      <Panel>
        <DataGrid
          empty="No orders here yet"
          rows={rows}
          onRowClick={(o) => navigate(`/seller/orders/${encodeURIComponent(o.id)}`)}
          columns={[
            { header: 'Order', cell: (o) => <b>{o.id}</b> },
            { header: 'Buyer', cell: (o) => o.buyer },
            {
              header: 'Items',
              cell: (o) => (
                <span className="muted">{o.lines.map((l) => `${l.quantity} ${l.name}`).join(', ')}</span>
              ),
            },
            { header: 'Total', cell: (o) => <b>{naira(subtotal(o))}</b> },
            { header: 'Delivery', cell: (o) => <span className="muted">{o.window}</span> },
            {
              header: 'Status',
              cell: (o) => <Pill tone={orderTone(o.status)}>{orderStatusLabel[o.status]}</Pill>,
            },
          ]}
        />
      </Panel>
    </>
  );
}
