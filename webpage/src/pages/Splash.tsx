import { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';

export default function Splash() {
  const navigate = useNavigate();

  useEffect(() => {
    const t = window.setTimeout(() => navigate('/onboarding', { replace: true }), 2900);
    return () => window.clearTimeout(t);
  }, [navigate]);

  return (
    <div className="splash">
      <div className="logo">
        <img src="/img/logo-icon.png" height={56} alt="" />
        <img src="/img/logo-wordmark.png" height={53} alt="Gofeira" />
      </div>
    </div>
  );
}
