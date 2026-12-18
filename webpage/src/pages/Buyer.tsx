import { useEffect, useRef, useState } from 'react';
import { Link, Navigate, useNavigate } from 'react-router-dom';
import { useBuyer } from '../state/buyer';

/** App screens that mean the buyer has signed out inside the app. */
const SIGNED_OUT = ['/customer/login', '/customer/signup', '/role-selection', '/onboarding'];

/**
 * The buyer side after sign in: a normal full-height web page with a header,
 * and the Gofeira app itself filling the column below. The app is the Flutter
 * web build (`npm run buyer:build`), served from /buyer-app/.
 */
export default function Buyer() {
  const buyer = useBuyer();
  const navigate = useNavigate();
  const frame = useRef<HTMLIFrameElement>(null);
  const [failed, setFailed] = useState(false);

  // The app signs out by going back to its own login screen. Catch that and
  // return to the web sign-in page instead.
  useEffect(() => {
    if (!buyer.signedIn) return;
    const timer = window.setInterval(() => {
      try {
        const hash = frame.current?.contentWindow?.location.hash ?? '';
        if (SIGNED_OUT.some((r) => hash.endsWith(r))) {
          buyer.signOut();
          navigate('/buyer/login', { replace: true });
        }
      } catch {
        // Not readable yet.
      }
    }, 400);
    return () => window.clearInterval(timer);
  }, [buyer, navigate]);

  if (!buyer.signedIn) return <Navigate to="/buyer/login" replace />;

  return (
    <div className="site">
      <header className="site-header">
        <Link to="/start" aria-label="Gofeira home" style={{ display: 'flex', alignItems: 'center' }}>
          <img src="/img/logo-icon.png" height={26} alt="" />
          <img src="/img/logo-wordmark.png" height={24} alt="Gofeira" style={{ marginLeft: 4 }} />
        </Link>
        <span className="grow" />
        <Link to="/seller/signup">Sell on Gofeira</Link>
      </header>
      <div className="site-body">
        <div className="app-column">
          {failed ? (
            <div className="buyer-missing">
              The buyer app hasn’t been built yet. Run <code>npm run buyer:build</code> in the
              webpage folder, then reload.
            </div>
          ) : (
            <iframe
              ref={frame}
              title="Gofeira buyer app"
              src="/buyer-app/index.html"
              style={{ display: 'block', width: '100%', height: '100%', border: 0 }}
              onError={() => setFailed(true)}
            />
          )}
        </div>
      </div>
    </div>
  );
}
