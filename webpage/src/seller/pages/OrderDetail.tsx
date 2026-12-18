import { useState } from 'react';
import { Navigate, useNavigate, useParams } from 'react-router-dom';
import { naira } from '../../lib/format';
import { useFeedback } from '../../state/feedback';
import { useSeller } from '../../state/seller';
import { fee, orderStatusLabel, payout, subtotal } from '../../state/types';
import { Btn, KV, Note, orderTone, PageHeader, Panel, Pill, Two } from '../ui';

/** "Check before you accept": the order, a checklist, and the actions. */
export default function OrderDetail() {
  const { id = '' } = useParams();
  const orderId = decodeURIComponent(id);
  const seller = useSeller();
  const navigate = useNavigate();
  const { confirm, toast } = useFeedback();
  const [inStock, setInStock] = useState(false);
  const [fresh, setFresh] = useState(false);

  const order = seller.orders.find((o) => o.id === orderId);
  if (!order) return <Navigate to="/seller/orders" replace />;
  const isNew = order.status === 'new';

  const decline = async () => {
    const ok = await confirm({
      icon: '✕',
      title: 'Decline this order?',
      message: `${order.buyer} will be told it can’t be fulfilled. Declining often affects your rating.`,
      confirmLabel: 'Decline order',
      cancelLabel: 'Keep order',
      danger: true,
    });
    if (!ok) return;
    seller.setOrderStatus(order.id, 'declined');
    navigate('/seller/orders');
  };

  return (
    <>
      <PageHeader
        title={order.id}
        subtitle={`Placed ${order.placed} · ${order.buyer}`}
        onBack={() => navigate('/seller/orders')}
        actions={<Pill tone={orderTone(order.status)}>{orderStatusLabel[order.status]}</Pill>}
      />
      <Two
        main={
          <>
            <Panel title={isNew ? 'Check before you accept' : 'Items'}>
              {order.lines.map((l) => (
                <div className="line" key={l.name}>
                  <span className="name">{l.name}</span>
                  <span className="muted">{l.quantity}</span>
                  <span className="bold">{naira(l.price)}</span>
                </div>
              ))}
              {isNew && (
                <>
                  <hr />
                  <label className="check">
                    <input type="checkbox" checked={inStock} onChange={(e) => setInStock(e.target.checked)} />
                    Everything is in stock
                  </label>
                  <label className="check">
                    <input type="checkbox" checked={fresh} onChange={(e) => setFresh(e.target.checked)} />
                    Produce is fresh and ready to pack
                  </label>
                </>
              )}
            </Panel>
            <Panel title="Delivery">
              <KV label="Buyer" value={order.buyer} />
              <KV label="Phone" value={order.phone} />
              <KV label="Area" value={order.area} />
              <KV label="Window" value={order.window} />
            </Panel>
          </>
        }
        side={
          <>
            <Panel title="Your payout">
              <KV label="Goods value" value={naira(subtotal(order))} />
              <KV label="Gofeira fee (5%)" value={`-${naira(fee(order))}`} />
              <hr />
              <KV label="You receive" value={naira(payout(order))} total />
            </Panel>
            <Panel>
              {order.status === 'new' && (
                <div style={{ display: 'grid', gap: 10 }}>
                  <Btn
                    block
                    disabled={!(inStock && fresh)}
                    onClick={() => {
                      seller.setOrderStatus(order.id, 'preparing');
                      toast('Order accepted. Start packing.', 'success');
                    }}
                  >
                    Accept order
                  </Btn>
                  <Btn block outlined danger onClick={decline}>
                    Decline order
                  </Btn>
                </div>
              )}
              {order.status === 'preparing' && (
                <Btn
                  block
                  onClick={() => {
                    seller.setOrderStatus(order.id, 'ready');
                    toast('A rider has been notified.', 'success');
                  }}
                >
                  Mark ready for pickup
                </Btn>
              )}
              {order.status === 'ready' && (
                <Note title="Waiting for pickup">A rider is on the way to collect this order.</Note>
              )}
              {order.status === 'delivered' && (
                <Note title="Complete">This order was delivered and paid out.</Note>
              )}
              {order.status === 'declined' && <Note title="Declined">You declined this order.</Note>}
            </Panel>
          </>
        }
      />
    </>
  );
}
