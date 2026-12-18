import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useFeedback } from '../../state/feedback';
import { useSeller } from '../../state/seller';
import type { Product } from '../../state/types';
import { Btn, Field, PageHeader, Panel, SelectField, ToggleRow, Two } from '../ui';

const CATEGORIES = [
  'Tomatoes', 'Peppers', 'Onions', 'Yams', 'Rice & grains',
  'Beans', 'Palm oil', 'Leafy greens', 'Poultry & eggs', 'Spices',
];
const UNITS = ['kg', 'crate', 'basket', 'bag', 'tuber', 'keg'];

/** Add or edit one product. */
export default function ProductEdit() {
  const { id } = useParams();
  const seller = useSeller();
  const navigate = useNavigate();
  const { toast } = useFeedback();
  const existing = id ? seller.products.find((p) => p.id === id) : undefined;

  const [name, setName] = useState(existing?.name ?? '');
  const [category, setCategory] = useState(existing?.category ?? '');
  const [unit, setUnit] = useState(existing?.unit ?? 'kg');
  const [price, setPrice] = useState(existing ? String(existing.price) : '');
  const [stock, setStock] = useState(existing ? String(existing.stock) : '');
  const [description, setDescription] = useState(existing?.description ?? '');
  const [listed, setListed] = useState(existing?.listed ?? true);

  const valid = name.trim() && category && price !== '' && stock !== '' && !isNaN(+price) && !isNaN(+stock);

  const save = () => {
    const qty = Math.max(0, Math.floor(+stock));
    const product: Product = {
      id: existing?.id ?? `p${Date.now()}`,
      name: name.trim(),
      category,
      unit,
      price: Math.max(0, Math.floor(+price)),
      stock: qty,
      listed: listed && qty > 0,
      description: description.trim(),
      illustration: existing?.illustration ?? 'crate',
    };
    seller.saveProduct(product);
    toast(existing ? 'Changes saved' : 'Product added', 'success');
    navigate('/seller/inventory');
  };

  return (
    <>
      <PageHeader
        title={existing ? 'Edit product' : 'Add product'}
        subtitle={existing ? 'Changes show to buyers straight away.' : 'Add something new to your stall.'}
        onBack={() => navigate('/seller/inventory')}
      />
      <Two
        main={
          <Panel title="Details">
            <Field label="Product name" value={name} onChange={setName} />
            <SelectField
              label="Category"
              value={category}
              onChange={setCategory}
              options={CATEGORIES}
              placeholder="Select a category"
            />
            <div className="row2">
              <Field label="Price (₦)" type="number" value={price} onChange={setPrice} />
              <SelectField label="Sold per" value={unit} onChange={setUnit} options={UNITS} />
            </div>
            <Field label="Quantity in stock" type="number" value={stock} onChange={setStock} />
            <div className="field">
              <label>Description</label>
              <textarea
                rows={3}
                value={description}
                placeholder="What makes it good?"
                onChange={(e) => setDescription(e.target.value)}
              />
            </div>
          </Panel>
        }
        side={
          <>
            <Panel title="Photo">
              <div
                style={{
                  height: 140,
                  borderRadius: 10,
                  background: 'var(--soft)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <img src={`/illustrations/${existing?.illustration ?? 'crate'}.svg`} height={90} alt="" />
              </div>
            </Panel>
            <Panel>
              <ToggleRow
                label="Listed for buyers"
                hint="Hidden automatically when stock hits zero."
                on={listed}
                onChange={setListed}
              />
              <div style={{ display: 'grid', gap: 8, marginTop: 10 }}>
                <Btn block disabled={!valid} onClick={save}>
                  {existing ? 'Save changes' : 'Add product'}
                </Btn>
                <Btn block outlined onClick={() => navigate('/seller/inventory')}>
                  Cancel
                </Btn>
              </div>
            </Panel>
          </>
        }
      />
    </>
  );
}
