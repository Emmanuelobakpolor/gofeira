import { type ReactNode } from 'react';
import type { OrderStatus } from '../state/types';

export type Tone = 'green' | 'amber' | 'red' | 'grey';

export function Pill({ children, tone = 'green' }: { children: ReactNode; tone?: Tone }) {
  return <span className={`pill ${tone === 'green' ? '' : tone}`}>{children}</span>;
}

export const orderTone = (s: OrderStatus): Tone =>
  s === 'new' ? 'amber' : s === 'delivered' ? 'grey' : s === 'declined' ? 'red' : 'green';

export function Btn({
  children,
  onClick,
  outlined,
  danger,
  block,
  disabled,
  icon,
}: {
  children: ReactNode;
  onClick?: () => void;
  outlined?: boolean;
  danger?: boolean;
  block?: boolean;
  disabled?: boolean;
  icon?: string;
}) {
  const cls = ['btn', outlined && 'outlined', danger && 'danger', block && 'block']
    .filter(Boolean)
    .join(' ');
  return (
    <button className={cls} onClick={onClick} disabled={disabled}>
      {icon && <span>{icon}</span>}
      {children}
    </button>
  );
}

export function PageHeader({
  title,
  subtitle,
  actions,
  onBack,
}: {
  title: string;
  subtitle?: string;
  actions?: ReactNode;
  onBack?: () => void;
}) {
  return (
    <div className="page-head">
      <div className="t">
        {onBack && (
          <button className="back" onClick={onBack}>
            ← Back
          </button>
        )}
        <h1>{title}</h1>
        {subtitle && <p>{subtitle}</p>}
      </div>
      {actions && <div className="acts">{actions}</div>}
    </div>
  );
}

export function Panel({
  title,
  action,
  onAction,
  children,
}: {
  title?: string;
  action?: string;
  onAction?: () => void;
  children: ReactNode;
}) {
  return (
    <section className="panel">
      {title && (
        <div className="ph">
          <h3>{title}</h3>
          {action && <button onClick={onAction}>{action}</button>}
        </div>
      )}
      {children}
    </section>
  );
}

export function Stat({
  label,
  value,
  note,
  tint,
}: {
  label: string;
  value: string;
  note: string;
  tint?: boolean;
}) {
  return (
    <div className={`stat ${tint ? 'tint' : ''}`}>
      <div className="l">{label}</div>
      <div className="v">{value}</div>
      <div className="n">{note}</div>
    </div>
  );
}

export function Stats({ children }: { children: ReactNode }) {
  return <div className="stats">{children}</div>;
}

export function Two({ main, side }: { main: ReactNode; side: ReactNode }) {
  return (
    <div className="two">
      <div className="col">{main}</div>
      <div className="col">{side}</div>
    </div>
  );
}

export function Note({
  title,
  children,
  amber,
}: {
  title?: string;
  children: ReactNode;
  amber?: boolean;
}) {
  return (
    <div className={`note ${amber ? 'amber' : ''}`}>
      {title && <b>{title}</b>}
      {children}
    </div>
  );
}

export function KV({ label, value, total }: { label: string; value: string; total?: boolean }) {
  return (
    <div className={`kv ${total ? 'total' : ''}`}>
      <span>{label}</span>
      <span>{value}</span>
    </div>
  );
}

export function Filters({
  options,
  value,
  onChange,
}: {
  options: string[];
  value: string;
  onChange: (v: string) => void;
}) {
  return (
    <div className="filters">
      {options.map((o) => (
        <button key={o} className={`chip ${o === value ? 'on' : ''}`} onClick={() => onChange(o)}>
          {o}
        </button>
      ))}
    </div>
  );
}

export function Switch({
  on,
  onChange,
  label,
}: {
  on: boolean;
  onChange: (v: boolean) => void;
  label: string;
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={on}
      aria-label={label}
      className={`switch ${on ? 'on' : ''}`}
      onClick={(e) => {
        e.stopPropagation();
        onChange(!on);
      }}
    />
  );
}

export function ToggleRow({
  label,
  hint,
  on,
  onChange,
}: {
  label: string;
  hint?: string;
  on: boolean;
  onChange: (v: boolean) => void;
}) {
  return (
    <div className="toggle-row">
      <div className="grow">
        {label}
        {hint && <small>{hint}</small>}
      </div>
      <Switch on={on} onChange={onChange} label={label} />
    </div>
  );
}

export function Field({
  label,
  value,
  onChange,
  type = 'text',
  placeholder,
  prefix,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  type?: string;
  placeholder?: string;
  prefix?: string;
}) {
  const input = (
    <input
      type={type}
      value={value}
      placeholder={placeholder}
      onChange={(e) => onChange(e.target.value)}
      aria-label={label}
    />
  );
  return (
    <div className="field">
      <label>{label}</label>
      {prefix ? (
        <div className="prefixed">
          <span>{prefix}</span>
          {input}
        </div>
      ) : (
        input
      )}
    </div>
  );
}

export function SelectField({
  label,
  value,
  onChange,
  options,
  placeholder,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  options: string[];
  placeholder?: string;
}) {
  return (
    <div className="field">
      <label>{label}</label>
      <select value={value} onChange={(e) => onChange(e.target.value)} aria-label={label}>
        {placeholder && (
          <option value="" disabled>
            {placeholder}
          </option>
        )}
        {options.map((o) => (
          <option key={o} value={o}>
            {o}
          </option>
        ))}
      </select>
    </div>
  );
}

/** Column definitions for [DataGrid]. */
export interface Column<T> {
  header: string;
  cell: (row: T) => ReactNode;
}

export function DataGrid<T>({
  columns,
  rows,
  onRowClick,
  empty = 'Nothing here yet',
}: {
  columns: Column<T>[];
  rows: T[];
  onRowClick?: (row: T) => void;
  empty?: string;
}) {
  if (rows.length === 0) return <div className="empty">{empty}</div>;
  return (
    <div className="table-wrap">
      <table className="grid">
        <thead>
          <tr>
            {columns.map((c, i) => (
              <th key={i}>{c.header}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((r, i) => (
            <tr key={i} className={onRowClick ? 'click' : ''} onClick={() => onRowClick?.(r)}>
              {columns.map((c, j) => (
                <td key={j}>{c.cell(r)}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function Illustration({ name, size = 24 }: { name: string; size?: number }) {
  return <img src={`/illustrations/${name}.svg`} alt="" height={size} width={size} />;
}
