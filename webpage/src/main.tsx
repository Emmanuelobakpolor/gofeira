import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App';
import { FeedbackProvider } from './state/feedback';
import { AdminProvider } from './state/admin';
import { BuyerProvider } from './state/buyer';
import { SellerProvider } from './state/seller';
import './styles.css';

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter>
      <FeedbackProvider>
        <SellerProvider>
          <BuyerProvider>
            <AdminProvider>
              <App />
            </AdminProvider>
          </BuyerProvider>
        </SellerProvider>
      </FeedbackProvider>
    </BrowserRouter>
  </StrictMode>,
);
