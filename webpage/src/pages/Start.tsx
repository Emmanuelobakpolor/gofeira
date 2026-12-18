import { useNavigate } from 'react-router-dom';
import { AuthLayout } from '../seller/AuthLayout';

/** "How will you use Gofeira?" */
export default function Start() {
  const navigate = useNavigate();
  return (
    <AuthLayout
      title="How will you use Gofeira?"
      subtitle="Choose how you want to get started. You can change this later."
      footer={
        <>
          <button className="btn link" onClick={() => navigate('/buyer/login')}>
            Buyer? Sign in
          </button>
          <button className="btn link" onClick={() => navigate('/seller/login')}>
            Seller? Sign in
          </button>
          <button className="btn link" onClick={() => navigate('/admin/login')}>
            Admin? Sign in
          </button>
        </>
      }
    >
      <button className="choice" onClick={() => navigate('/buyer/signup')}>
        <div className="ico">🛍</div>
        <div>
          <b>I’m a buyer</b>
          <span>Shop fresh food from local markets, delivered to you.</span>
        </div>
        <div className="chev">›</div>
      </button>
      <button className="choice" onClick={() => navigate('/seller/signup')}>
        <div className="ico">🏪</div>
        <div>
          <b>I’m a seller</b>
          <span>List your stall, take orders and get paid.</span>
        </div>
        <div className="chev">›</div>
      </button>
    </AuthLayout>
  );
}
