import { useNavigate } from 'react-router-dom';

export default function NotFound() {
  const navigate = useNavigate();
  return (
    <div className="notfound">
      <h1>404</h1>
      <h2>Page not found</h2>
      <p>The page you’re looking for doesn’t exist or was moved.</p>
      <div className="a-toolbar" style={{ justifyContent: 'center' }}>
        <button className="btn outlined sm" onClick={() => navigate(-1)}>
          Go back
        </button>
        <button className="btn sm" onClick={() => navigate('/admin/dashboard')}>
          Go to dashboard
        </button>
      </div>
    </div>
  );
}
