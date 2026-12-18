import { useState } from 'react';
import { naira } from '../../lib/format';
import { useFeedback } from '../../state/feedback';
import { useSeller } from '../../state/seller';
import { Btn, DataGrid, Filters, PageHeader, Panel, Pill, Stat, Stats, type Tone } from '../ui';

interface Txn {
  date: string;
  ref: string;
  kind: 'Order' | 'Payout' | 'Refund';
  amount: number;
  status: string;
}

const TXNS: Txn[] = [
  { date: 'Fri 27 Nov', ref: 'Weekly payout', kind: 'Payout', amount: -318000, status: 'Paid' },
  { date: 'Thu 26 Nov', ref: '#GF-20470', kind: 'Order', amount: 7125, status: 'Cleared' },
  { date: 'Thu 26 Nov', ref: '#GF-20466', kind: 'Order', amount: 52250, status: 'Cleared' },
  { date: 'Wed 25 Nov', ref: '#GF-20459', kind: 'Order', amount: 36100, status: 'Cleared' },
  { date: 'Tue 24 Nov', ref: '#GF-20441', kind: 'Order', amount: 24700, status: 'Pending' },
  { date: 'Mon 23 Nov', ref: '#GF-20432', kind: 'Refund', amount: -9500, status: 'Refunded' },
];

const FILTERS = ['All', 'Orders', 'Payouts', 'Refunds'];
const tone = (s: string): Tone =>
  s === 'Pending' ? 'amber' : s === 'Refunded' ? 'red' : s === 'Paid' ? 'grey' : 'green';

export default function Earnings() {
  const seller = useSeller();
  const { confirm, toast } = useFeedback();
  const [filter, setFilter] = useState('All');
  const [available, setAvailable] = useState(412000);
  const rows = TXNS.filter((t) => filter === 'All' || `${t.kind}s` === filter);
  const bank = seller.profile.bank;

  const withdraw = async () => {
    const ok = await confirm({
      icon: '₦',
      title: `Withdraw ${naira(available)}?`,
      message: `It goes to ${bank || 'your bank account'} within one business day.`,
      confirmLabel: 'Withdraw',
    });
    if (!ok) return;
    setAvailable(0);
    toast('Withdrawal requested', 'success');
  };

  return (
    <>
      <PageHeader
        title="Earnings & payouts"
        subtitle="Your balance, what’s on its way and every transaction."
        actions={
          <Btn icon="↑" disabled={available <= 0} onClick={withdraw}>
            Withdraw
          </Btn>
        }
      />
      <Stats>
        <Stat tint label="Available" value={naira(available)} note="ready to withdraw" />
        <Stat label="Pending" value="₦92,000" note="clears after delivery" />
        <Stat label="Paid this month" value="₦1,240,000" note="4 payouts" />
        <Stat label="Lifetime" value="₦9,860,000" note="since you joined" />
      </Stats>
      <div className="gap16" />
      <Panel>
        <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
          <div
            style={{
              height: 44,
              width: 44,
              borderRadius: 12,
              background: 'var(--primary-light)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              fontSize: 20,
            }}
          >
            📅
          </div>
          <div>
            <div className="bold">Next payout: Friday 4 Dec</div>
            <div className="muted" style={{ fontSize: 12, marginTop: 2 }}>
              Goes to {bank ? `${bank} · ${seller.profile.accountNumber}` : 'your bank account'}
            </div>
          </div>
        </div>
      </Panel>
      <div className="gap16" />
      <Panel title="Transactions">
        <Filters options={FILTERS} value={filter} onChange={setFilter} />
        <DataGrid
          rows={rows}
          columns={[
            { header: 'Date', cell: (t) => <span className="muted">{t.date}</span> },
            { header: 'Reference', cell: (t) => <b>{t.ref}</b> },
            { header: 'Type', cell: (t) => t.kind },
            {
              header: 'Amount',
              cell: (t) => (
                <b style={{ color: t.amount < 0 ? 'var(--text)' : 'var(--primary)' }}>
                  {t.amount < 0 ? '-' : '+'}
                  {naira(Math.abs(t.amount))}
                </b>
              ),
            },
            { header: 'Status', cell: (t) => <Pill tone={tone(t.status)}>{t.status}</Pill> },
          ]}
        />
      </Panel>
    </>
  );
}
