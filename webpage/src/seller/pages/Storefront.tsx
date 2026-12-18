import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { naira } from '../../lib/format';
import { useFeedback } from '../../state/feedback';
import { useSeller } from '../../state/seller';
import { Btn, Illustration, KV, Note, PageHeader, Panel, Pill, ToggleRow, Two } from '../ui';

/** "My storefront & market presence": how buyers see the stall. */
export default function Storefront() {
  const seller = useSeller();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [open, setOpen] = useState(true);
  const listed = seller.products.filter((p) => p.listed);

  return (
    <>
      <PageHeader
        title="My storefront & market presence"
        subtitle={`This is how buyers see ${seller.profile.businessName}.`}
        actions={
          <Btn outlined icon="👁" onClick={() => navigate('/buyer')}>
            Preview as buyer
          </Btn>
        }
      />
      <Two
        main={
          <>
            <div>
              <div className="awning">
                {Array.from({ length: 12 }, (_, i) => (
                  <i key={i} />
                ))}
              </div>
              <div className="store-card">
                <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                  <h2 style={{ flex: 1, fontSize: 20 }}>{seller.profile.businessName}</h2>
                  <Pill>Verified stall</Pill>
                </div>
                <p className="muted" style={{ fontSize: 13, margin: '4px 0 10px' }}>
                  {seller.profile.market} · 4.9 ★ (675 reviews)
                </p>
                <p style={{ fontSize: 13, lineHeight: 1.5 }}>
                  Fresh tomatoes, peppers and onions, picked every morning and packed the same day.
                </p>
              </div>
            </div>
            <Panel
              title={`What buyers see (${listed.length} products)`}
              action="Manage inventory"
              onAction={() => navigate('/seller/inventory')}
            >
              <div className="pgrid">
                {listed.map((p) => (
                  <div className="pcard" key={p.id}>
                    <div className="pic">
                      <Illustration name={p.illustration} size={54} />
                    </div>
                    <b>{p.name}</b>
                    <span>
                      {naira(p.price)} / {p.unit}
                    </span>
                  </div>
                ))}
              </div>
            </Panel>
          </>
        }
        side={
          <>
            <Panel title="Store status">
              <ToggleRow
                label={open ? 'Open for orders' : 'Closed'}
                hint={open ? 'Buyers can order right now.' : 'Your stall is hidden from buyers.'}
                on={open}
                onChange={setOpen}
              />
            </Panel>
            <Panel title="Stall details">
              <KV label="Market" value={seller.profile.market} />
              <KV label="Stall" value="Row C, No. 14" />
              <KV label="Hours" value="6:00 am – 6:00 pm" />
              <KV label="Phone" value={`+234 ${seller.profile.phone}`} />
              <div style={{ marginTop: 10 }}>
                <Btn block outlined onClick={() => toast('Storefront editing is coming soon')}>
                  Edit storefront
                </Btn>
              </div>
            </Panel>
            <Note title="Tip">Stalls with photos and full descriptions get more orders.</Note>
          </>
        }
      />
    </>
  );
}
