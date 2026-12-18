import { useEffect, useState } from 'react';
import { Navigate, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useSeller } from '../state/seller';

const NAV = [
  { to: '/seller/dashboard', label: 'Overview', icon: '▦' },
  { to: '/seller/orders', label: 'Orders', icon: '🧾' },
  { to: '/seller/inventory', label: 'Inventory', icon: '📦' },
  { to: '/seller/storefront', label: 'Storefront', icon: '🏪' },
  { to: '/seller/earnings', label: 'Earnings & payouts', icon: '💳' },
  { to: '/seller/analytics', label: 'Analytics', icon: '📊' },
  { to: '/seller/markets', label: 'Markets', icon: '🗺' },
  { to: '/seller/settings', label: 'Notifications & settings', icon: '⚙' },
];

/** Dashboard frame: sidebar (a drawer on narrow screens), top bar, page. */
export default function Shell() {
  const seller = useSeller();
  const navigate = useNavigate();
  const location = useLocation();
  const [open, setOpen] = useState(false);

  // Close the drawer and return to the top on every page change.
  useEffect(() => {
    setOpen(false);
    window.scrollTo(0, 0);
  }, [location.pathname]);

  // Sellers only see the dashboard once approved.
  if (seller.status !== 'approved') return <Navigate to="/seller/login" replace />;

  const current = NAV.find((n) => location.pathname.startsWith(n.to));

  return (
    <div className="shell">
      <div className={`scrim ${open ? 'open' : ''}`} onClick={() => setOpen(false)} />
      <aside className={`sidebar ${open ? 'open' : ''}`}>
        <div className="brand">
          <img src="/img/logo-icon.png" height={26} alt="" />
          <img src="/img/logo-wordmark.png" height={24} alt="Gofeira" style={{ marginLeft: 4 }} />
        </div>
        <nav>
          {NAV.map((n) => (
            <NavLink
              key={n.to}
              to={n.to}
              className={({ isActive }) => `navlink ${isActive ? 'active' : ''}`}
            >
              <span className="i">{n.icon}</span>
              {n.label}
            </NavLink>
          ))}
        </nav>
        <div className="foot">
          <div className="note">
            <b>Next payout</b>
            Payouts go out every Friday.
          </div>
          <button className="navlink" onClick={() => navigate('/start', { replace: true })}>
            <span className="i">⎋</span>
            Log out
          </button>
        </div>
      </aside>
      <div className="main">
        <header className="topbar">
          <button className="menu-btn" aria-label="Menu" onClick={() => setOpen(true)}>
            ☰
          </button>
          <h2>{current?.label ?? 'Dashboard'}</h2>
          <span className="biz">{seller.profile.businessName}</span>
          <div className="avatar">{seller.profile.ownerName[0] ?? '?'}</div>
        </header>
        <div className="content">
          <div className="inner">
            <Outlet />
          </div>
        </div>
      </div>
    </div>
  );
}
