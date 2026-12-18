import { useEffect, useRef, useState } from 'react';
import { Navigate, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useAdmin } from '../../state/admin';
import { useFeedback } from '../../state/feedback';
import { Avatar, Modal } from './ui';
import { CITIES, CUSTOMERS, GOODS, NOTIFICATIONS, ORDERS } from './data';
import './admin.css';

const GROUPS: { label?: string; items: { to: string; label: string; icon: string; badge?: number }[] }[] = [
  {
    items: [
      { to: '/admin/dashboard', label: 'Dashboard', icon: '▦' },
      { to: '/admin/reports', label: 'Reports', icon: '📈' },
    ],
  },
  {
    label: 'OPERATIONS',
    items: [
      { to: '/admin/orders', label: 'Orders', icon: '🧾', badge: 12 },
      { to: '/admin/delivery', label: 'Delivery', icon: '🚚' },
      { to: '/admin/kitchen', label: 'Kitchen', icon: '🍳' },
      { to: '/admin/riders', label: 'Riders', icon: '🏍' },
      { to: '/admin/chefs', label: 'Chefs', icon: '👩‍🍳' },
    ],
  },
  {
    label: 'CATALOGUE',
    items: [
      { to: '/admin/markets', label: 'Markets', icon: '🗺' },
      { to: '/admin/goods', label: 'Goods', icon: '📦' },
      { to: '/admin/sellers', label: 'Sellers', icon: '🏪' },
    ],
  },
  {
    label: 'PEOPLE & MONEY',
    items: [
      { to: '/admin/customers', label: 'Customers', icon: '👥' },
      { to: '/admin/wholesale', label: 'Wholesale', icon: '🏢' },
      { to: '/admin/payments', label: 'Payments', icon: '💳' },
    ],
  },
  {
    label: 'SUPPORT & GROWTH',
    items: [
      { to: '/admin/disputes', label: 'Disputes', icon: '⚖' },
      { to: '/admin/reviews', label: 'Reviews', icon: '⭐' },
      { to: '/admin/support', label: 'Support inbox', icon: '💬' },
      { to: '/admin/promotions', label: 'Promotions', icon: '🏷' },
      { to: '/admin/content', label: 'App content', icon: '🖼' },
    ],
  },
  {
    label: 'SETTINGS',
    items: [
      { to: '/admin/pricing', label: 'Services & pricing', icon: '₦' },
      { to: '/admin/settings', label: 'General settings', icon: '⚙' },
    ],
  },
];

/** Session length before the "Session expired" dialog (demo). */
const IDLE_MS = 30 * 60 * 1000;

export default function AdminShell() {
  const admin = useAdmin();
  const navigate = useNavigate();
  const location = useLocation();
  const { confirm, toast } = useFeedback();
  const [open, setOpen] = useState(false);
  const [menu, setMenu] = useState<'none' | 'bell' | 'me'>('none');
  const [q, setQ] = useState('');
  const [city, setCity] = useState(CITIES[0]);
  const [expired, setExpired] = useState(false);
  const [read, setRead] = useState(false);
  const idle = useRef<number | undefined>(undefined);

  // Close the drawer and menus, and scroll to the top, on every page change.
  useEffect(() => {
    setOpen(false);
    setMenu('none');
    setQ('');
    window.scrollTo(0, 0);
  }, [location.pathname]);

  // Sign the admin out after a long stretch with no activity.
  useEffect(() => {
    const reset = () => {
      window.clearTimeout(idle.current);
      idle.current = window.setTimeout(() => setExpired(true), IDLE_MS);
    };
    reset();
    window.addEventListener('pointerdown', reset);
    window.addEventListener('keydown', reset);
    return () => {
      window.clearTimeout(idle.current);
      window.removeEventListener('pointerdown', reset);
      window.removeEventListener('keydown', reset);
    };
  }, []);

  if (!admin.signedIn) return <Navigate to="/admin/login" replace />;

  const signOut = async () => {
    setMenu('none');
    const ok = await confirm({
      title: 'Sign out of Gofeira admin?',
      message: 'You’ll need to sign in again to continue.',
      confirmLabel: 'Sign out',
      cancelLabel: 'Cancel',
      icon: '⎋',
      danger: true,
    });
    if (ok) {
      admin.signOut();
      navigate('/admin/login', { replace: true });
    }
  };

  const term = q.trim().toLowerCase();
  const hits = term
    ? {
        orders: ORDERS.filter((o) => (o.id + o.customer).toLowerCase().includes(term)).slice(0, 3),
        goods: GOODS.filter((g) => g.name.toLowerCase().includes(term)).slice(0, 3),
        people: CUSTOMERS.filter((c) => c.name.toLowerCase().includes(term)).slice(0, 3),
      }
    : null;
  const none = hits && !hits.orders.length && !hits.goods.length && !hits.people.length;
  const unread = read ? 0 : NOTIFICATIONS.filter((n) => n.unread).length;

  return (
    <div className="adm" onClick={() => menu !== 'none' && setMenu('none')}>
      <div className={`adm-scrim ${open ? 'open' : ''}`} onClick={() => setOpen(false)} />
      <aside className={`adm-side ${open ? 'open' : ''}`}>
        <div className="adm-brand">
          <span className="wm">
            <img src="/img/logo-icon.png" height={20} alt="" />
            <img src="/img/logo-wordmark.png" height={18} alt="Gofeira" />
          </span>
          <small>Admin console</small>
        </div>
        <nav className="adm-nav">
          {GROUPS.map((g, gi) => (
            <div key={gi}>
              {g.label && <h6>{g.label}</h6>}
              {g.items.map((n) => (
                <NavLink key={n.to} to={n.to} className={({ isActive }) => (isActive ? 'active' : '')}>
                  <span className="i">{n.icon}</span>
                  {n.label}
                  {n.badge && <span className="n">{n.badge}</span>}
                </NavLink>
              ))}
            </div>
          ))}
        </nav>
        <div className="adm-me">
          <Avatar name="Adaeze Okoye" tone="orange" />
          <div>
            <b>Adaeze Okoye</b>
            <small>Admin</small>
          </div>
        </div>
      </aside>

      <div className="adm-main">
        <header className="adm-top" onClick={(e) => e.stopPropagation()}>
          <button className="menu-btn" aria-label="Menu" onClick={() => setOpen(true)}>
            ☰
          </button>
          <div className="adm-gsearch">
            <input
              value={q}
              onChange={(e) => setQ(e.target.value)}
              placeholder="Search orders, goods, customers…"
              aria-label="Search"
            />
            {hits && (
              <div className="pop left">
                {none && <div className="empty">No results for “{q}”.</div>}
                {hits.orders.length > 0 && <h6>Orders</h6>}
                {hits.orders.map((o) => (
                  <button key={o.id} className="row" onClick={() => navigate(`/admin/orders/${o.id}`)}>
                    <span>
                      <b>#{o.id}</b>
                      <small>{o.customer}</small>
                    </span>
                  </button>
                ))}
                {hits.goods.length > 0 && <h6>Goods</h6>}
                {hits.goods.map((g) => (
                  <button key={g.name} className="row" onClick={() => navigate('/admin/goods')}>
                    <span>
                      <b>{g.emoji} {g.name}</b>
                      <small>{g.category}</small>
                    </span>
                  </button>
                ))}
                {hits.people.length > 0 && <h6>Customers</h6>}
                {hits.people.map((c) => (
                  <button key={c.id} className="row" onClick={() => navigate(`/admin/customers/${c.id}`)}>
                    <span>
                      <b>{c.name}</b>
                      <small>{c.email}</small>
                    </span>
                  </button>
                ))}
              </div>
            )}
          </div>
          <select className="a-select" value={city} aria-label="City" onChange={(e) => setCity(e.target.value)}>
            {CITIES.map((c) => (
              <option key={c}>{c}</option>
            ))}
          </select>
          <span className="grow" />
          <div style={{ position: 'relative' }}>
            <button className="icon-btn" aria-label="Notifications" onClick={() => setMenu(menu === 'bell' ? 'none' : 'bell')}>
              🔔{unread > 0 && <span className="dot" />}
            </button>
            {menu === 'bell' && (
              <div className="pop">
                <div className="head">
                  Notifications
                  <button
                    onClick={() => {
                      setRead(true);
                      toast('All caught up', 'success');
                    }}
                  >
                    Mark all as read
                  </button>
                </div>
                {NOTIFICATIONS.map((n) => (
                  <button key={n.title} className={`row ${n.unread && !read ? 'unread' : ''}`} onClick={() => navigate(n.to)}>
                    <span style={{ flex: 1 }}>
                      <b>{n.title}</b>
                      <small>{n.note}</small>
                    </span>
                    <small>{n.time}</small>
                  </button>
                ))}
              </div>
            )}
          </div>
          <div style={{ position: 'relative' }}>
            <button style={{ border: 'none', background: 'none', padding: 0 }} aria-label="Account menu" onClick={() => setMenu(menu === 'me' ? 'none' : 'me')}>
              <Avatar name="Adaeze Okoye" />
            </button>
            {menu === 'me' && (
              <div className="pop" style={{ width: 240 }}>
                <div style={{ padding: '8px 8px 4px' }}>
                  <b>Adaeze Okoye</b>
                  <br />
                  <small className="muted">{admin.email || 'adaeze@gofeira.ng'}</small>
                </div>
                <hr />
                {[
                  ['My profile', '/admin/account'],
                  ['Security', '/admin/account?tab=Security'],
                  ['Notification preferences', '/admin/account?tab=Notifications'],
                  ['Activity log', '/admin/account?tab=Activity'],
                ].map(([label, to]) => (
                  <button key={label} className="row" onClick={() => navigate(to)}>
                    <b style={{ fontWeight: 500 }}>{label}</b>
                  </button>
                ))}
                <hr />
                <button className="row" onClick={signOut}>
                  <b style={{ color: 'var(--error)' }}>Sign out</b>
                </button>
              </div>
            )}
          </div>
        </header>
        <div className="adm-content">
          <div className="inner">
            <Outlet context={{ city }} />
          </div>
        </div>
      </div>

      {expired && (
        <Modal
          title="Session expired"
          subtitle="For your security you were signed out after 30 minutes of inactivity."
          onClose={() => undefined}
          actions={
            <button
              className="btn sm"
              onClick={() => {
                admin.signOut();
                navigate('/admin/login', { replace: true });
              }}
            >
              Sign in again
            </button>
          }
        />
      )}
    </div>
  );
}
