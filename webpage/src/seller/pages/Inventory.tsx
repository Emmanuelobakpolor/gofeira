import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { naira } from '../../lib/format';
import { useFeedback } from '../../state/feedback';
import { useSeller } from '../../state/seller';
import { isLow, isOut, type Product } from '../../state/types';
import { Btn, DataGrid, Filters, Illustration, PageHeader, Panel, Pill, Stat, Stats, Switch } from '../ui';

const FILTERS = ['All', 'Low stock', 'Out of stock', 'Unlisted'];

const matches = (filter: string, p: Product) =>
  filter === 'Low stock' ? isLow(p) : filter === 'Out of stock' ? isOut(p) : filter === 'Unlisted' ? !p.listed : true;

export default function Inventory() {
  const seller = useSeller();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const [filter, setFilter] = useState('All');
  const all = seller.products;
  const rows = all.filter((p) => matches(filter, p));

  return (
    <>
      <PageHeader
        title="Inventory"
        subtitle="Keep stock and prices up to date so buyers see what you have."
        actions={
          <Btn icon="+" onClick={() => navigate('/seller/inventory/new')}>
            Add product
          </Btn>
        }
      />
      <Stats>
        <Stat label="Products" value={`${all.length}`} note="in your stall" />
        <Stat label="Listed" value={`${all.filter((p) => p.listed).length}`} note="visible to buyers" />
        <Stat label="Low stock" value={`${all.filter(isLow).length}`} note="5 or fewer left" />
        <Stat label="Out of stock" value={`${all.filter(isOut).length}`} note="hidden from buyers" />
      </Stats>
      <div className="gap16" />
      <Filters options={FILTERS} value={filter} onChange={setFilter} />
      <Panel>
        <DataGrid
          empty="Nothing matches this filter"
          rows={rows}
          onRowClick={(p) => navigate(`/seller/inventory/${p.id}`)}
          columns={[
            {
              header: 'Product',
              cell: (p) => (
                <div className="prod-cell">
                  <span className="thumb">
                    <Illustration name={p.illustration} />
                  </span>
                  <b>{p.name}</b>
                </div>
              ),
            },
            { header: 'Category', cell: (p) => <span className="muted">{p.category}</span> },
            { header: 'Price', cell: (p) => `${naira(p.price)} / ${p.unit}` },
            {
              header: 'In stock',
              cell: (p) =>
                isOut(p) ? <Pill tone="red">Out</Pill> : isLow(p) ? <Pill tone="amber">{p.stock} left</Pill> : `${p.stock} ${p.unit}s`,
            },
            {
              header: 'Listed',
              cell: (p) => (
                <Switch
                  label={`List ${p.name}`}
                  on={p.listed}
                  onChange={(v) => {
                    if (v && isOut(p)) return toast(`Add stock before listing ${p.name}`, 'error');
                    seller.setListed(p.id, v);
                  }}
                />
              ),
            },
            { header: '', cell: () => <span className="muted">›</span> },
          ]}
        />
      </Panel>
    </>
  );
}
