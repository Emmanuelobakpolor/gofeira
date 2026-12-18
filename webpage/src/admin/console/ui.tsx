import { useEffect, type ReactNode } from 'react';

export type Tone = 'green' | 'amber' | 'red' | 'grey' | 'blue';

export function Tag({ children, tone = 'green' }: { children: ReactNode; tone?: Tone }) {
  return <span className={`tag ${tone}`}>{children}</span>;
}

/** Tone for the status words used across the console. */
export function statusTone(s: string): Tone {
  const v = s.toLowerCase();
  if (/(cancel|failed|blocked|rejected|open|out of stock|overdue|offline|flagged|refund)/.test(v)) return 'red';
  if (/(pending|packing|cleaning|preparing|low|review|investigating|scheduled|coming|not started|assigned|draft)/.test(v)) return 'amber';
  if (/(out for delivery|new|retail|released|in progress)/.test(v)) return 'blue';
  if (/(delivered|paid|live|active|approved|verified|resolved|in stock|published|connected|confirmed|on)/.test(v)) return 'green';
  return 'grey';
}

export function Status({ children }: { children: string }) {
  return <Tag tone={statusTone(children)}>{children}</Tag>;
}

export interface Col<T> {
  h: string;
  r: (row: T) => ReactNode;
  align?: 'right';
}

export function Table<T>({
  cols,
  rows,
  onRow,
  empty = 'Nothing to show yet.',
}: {
  cols: Col<T>[];
  rows: T[];
  onRow?: (row: T) => void;
  empty?: string;
}) {
  if (!rows.length) return <div className="empty">{empty}</div>;
  return (
    <div className="table-wrap">
      <table className="grid">
        <thead>
          <tr>
            {cols.map((c) => (
              <th key={c.h} style={c.align ? { textAlign: c.align } : undefined}>
                {c.h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row, i) => (
            <tr key={i} className={onRow ? 'click' : ''} onClick={onRow ? () => onRow(row) : undefined}>
              {cols.map((c) => (
                <td key={c.h} style={c.align ? { textAlign: c.align } : undefined}>
                  {c.r(row)}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function Tabs({
  tabs,
  value,
  onChange,
}: {
  tabs: string[];
  value: string;
  onChange: (v: string) => void;
}) {
  return (
    <div className="a-tabs" role="tablist">
      {tabs.map((t) => (
        <button key={t} role="tab" aria-selected={t === value} className={t === value ? 'on' : ''} onClick={() => onChange(t)}>
          {t}
        </button>
      ))}
    </div>
  );
}

function useEscape(onClose: () => void) {
  useEffect(() => {
    const h = (e: KeyboardEvent) => e.key === 'Escape' && onClose();
    window.addEventListener('keydown', h);
    return () => window.removeEventListener('keydown', h);
  }, [onClose]);
}

/** Centred dialog with a footer for its buttons. */
export function Modal({
  title,
  subtitle,
  onClose,
  actions,
  children,
  wide,
}: {
  title: string;
  subtitle?: string;
  onClose: () => void;
  actions?: ReactNode;
  children?: ReactNode;
  wide?: boolean;
}) {
  useEscape(onClose);
  return (
    <div className="a-back" onClick={onClose}>
      <div className={`a-modal ${wide ? 'wide' : ''}`} role="dialog" aria-modal aria-label={title} onClick={(e) => e.stopPropagation()}>
        <div className="a-mh">
          <div>
            <h3>{title}</h3>
            {subtitle && <p>{subtitle}</p>}
          </div>
          <button className="x" aria-label="Close" onClick={onClose}>
            ✕
          </button>
        </div>
        <div className="a-mb">{children}</div>
        {actions && <div className="a-mf">{actions}</div>}
      </div>
    </div>
  );
}

/** Panel that slides in from the right, for create / edit forms. */
export function Drawer({
  title,
  onClose,
  actions,
  children,
}: {
  title: string;
  onClose: () => void;
  actions?: ReactNode;
  children: ReactNode;
}) {
  useEscape(onClose);
  return (
    <div className="a-back right" onClick={onClose}>
      <aside className="a-drawer" role="dialog" aria-modal aria-label={title} onClick={(e) => e.stopPropagation()}>
        <div className="a-mh">
          <h3>{title}</h3>
          <button className="x" aria-label="Close" onClick={onClose}>
            ✕
          </button>
        </div>
        <div className="a-mb grow">{children}</div>
        {actions && <div className="a-mf">{actions}</div>}
      </aside>
    </div>
  );
}

/** Labelled input / select / textarea. */
export function F({
  label,
  value,
  onChange,
  options,
  type = 'text',
  placeholder,
  rows,
  hint,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  options?: string[];
  type?: string;
  placeholder?: string;
  rows?: number;
  hint?: string;
}) {
  return (
    <div className="field">
      <label>{label}</label>
      {options ? (
        <select value={value} onChange={(e) => onChange(e.target.value)} aria-label={label}>
          {options.map((o) => (
            <option key={o}>{o}</option>
          ))}
        </select>
      ) : rows ? (
        <textarea rows={rows} value={value} placeholder={placeholder} onChange={(e) => onChange(e.target.value)} aria-label={label} />
      ) : (
        <input type={type} value={value} placeholder={placeholder} onChange={(e) => onChange(e.target.value)} aria-label={label} />
      )}
      {hint && <small className="hint-line" style={{ display: 'block', margin: '4px 0 0' }}>{hint}</small>}
    </div>
  );
}

/** Radio list used in the status, refund and review dialogs. */
export function Choice({
  options,
  value,
  onChange,
}: {
  options: { value: string; label: string; hint?: string; right?: string }[];
  value: string;
  onChange: (v: string) => void;
}) {
  return (
    <div className="choices">
      {options.map((o) => (
        <button key={o.value} type="button" className={o.value === value ? 'on' : ''} onClick={() => onChange(o.value)}>
          <i />
          <span>
            <b>{o.label}</b>
            {o.hint && <small>{o.hint}</small>}
          </span>
          {o.right && <em>{o.right}</em>}
        </button>
      ))}
    </div>
  );
}

export function Search({
  value,
  onChange,
  placeholder = 'Search',
}: {
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
}) {
  return (
    <input className="a-search" value={value} placeholder={placeholder} aria-label={placeholder} onChange={(e) => onChange(e.target.value)} />
  );
}

export function Select({
  value,
  onChange,
  options,
  label,
}: {
  value: string;
  onChange: (v: string) => void;
  options: string[];
  label: string;
}) {
  return (
    <select className="a-select" value={value} aria-label={label} onChange={(e) => onChange(e.target.value)}>
      {options.map((o) => (
        <option key={o}>{o}</option>
      ))}
    </select>
  );
}

export function Toolbar({ children }: { children: ReactNode }) {
  return <div className="a-toolbar">{children}</div>;
}

export function Avatar({ name, size = 34, tone }: { name: string; size?: number; tone?: 'orange' | 'green' }) {
  const initials = name
    .split(' ')
    .map((p) => p[0])
    .slice(0, 2)
    .join('');
  return (
    <span className={`a-avatar ${tone ?? ''}`} style={{ width: size, height: size, fontSize: size * 0.38 }}>
      {initials}
    </span>
  );
}

/** Small stat card: label, value, change. */
export function Kpi({
  label,
  value,
  change,
  tone = 'green',
}: {
  label: string;
  value: string;
  change?: string;
  tone?: Tone;
}) {
  return (
    <div className="a-kpi">
      <div className="l">{label}</div>
      <div className="v">{value}</div>
      {change && <Tag tone={tone}>{change}</Tag>}
    </div>
  );
}

export function KpiRow({ children }: { children: ReactNode }) {
  return <div className="a-kpis">{children}</div>;
}

/** Line chart with an area fill, drawn in SVG. */
export function LineChart({ values, labels }: { values: number[]; labels: string[] }) {
  const w = 600;
  const h = 170;
  const pad = 14;
  const max = Math.max(...values) * 1.1;
  const min = Math.min(...values) * 0.8;
  const x = (i: number) => pad + (i * (w - pad * 2)) / (values.length - 1);
  const y = (v: number) => h - pad - ((v - min) / (max - min)) * (h - pad * 2);
  const pts = values.map((v, i) => `${x(i)},${y(v)}`).join(' ');
  const last = values.length - 1;
  return (
    <div className="a-line">
      <svg viewBox={`0 0 ${w} ${h}`} preserveAspectRatio="none" role="img" aria-label="Orders over time">
        {[0.25, 0.5, 0.75].map((g) => (
          <line key={g} x1={0} x2={w} y1={h * g} y2={h * g} stroke="var(--divider)" />
        ))}
        <polygon points={`${x(0)},${h} ${pts} ${x(last)},${h}`} fill="var(--primary-light)" opacity="0.8" />
        <polyline points={pts} fill="none" stroke="var(--primary)" strokeWidth="2" vectorEffect="non-scaling-stroke" />
        {values.map((v, i) => (
          <circle key={i} cx={x(i)} cy={y(v)} r={i === last ? 4.5 : 3} fill="#fff" stroke="var(--primary)" strokeWidth="2" vectorEffect="non-scaling-stroke" />
        ))}
      </svg>
      <div className="xl">
        {labels.map((l) => (
          <span key={l}>{l}</span>
        ))}
      </div>
    </div>
  );
}

/** Horizontal bar with a label and a value on the right. */
export function Meter({ label, value, pct, tone }: { label: string; value: string; pct: number; tone?: 'orange' }) {
  return (
    <div className="a-meter">
      <span>{label}</span>
      <div className="bar">
        <i className={tone} style={{ width: `${pct}%` }} />
      </div>
      <b>{value}</b>
    </div>
  );
}

export function Stepper({ steps, current }: { steps: string[]; current: number }) {
  return (
    <ol className="a-steps">
      {steps.map((s, i) => (
        <li key={s} className={i < current ? 'done' : i === current ? 'now' : ''}>
          <i>{i < current ? '✓' : i + 1}</i>
          <span>{s}</span>
        </li>
      ))}
    </ol>
  );
}

export function ProductThumb({ emoji }: { emoji: string }) {
  return <span className="a-thumb">{emoji}</span>;
}

/** Row of key / value lines used on detail pages. */
export function Facts({ rows }: { rows: [string, ReactNode][] }) {
  return (
    <div className="a-facts">
      {rows.map(([k, v]) => (
        <div key={k}>
          <span>{k}</span>
          <b>{v}</b>
        </div>
      ))}
    </div>
  );
}
