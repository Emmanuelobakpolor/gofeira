import { Navigate, Route, Routes } from 'react-router-dom';
import { AdminAuth } from './admin/auth';
import AdminShell from './admin/console/Shell';
import AdminDashboard from './admin/console/pages/Dashboard';
import Account from './admin/console/pages/Account';
import { Chefs, Delivery, Riders } from './admin/console/pages/Operations';
import { Customers, CustomerDetail, Payments, Wholesale } from './admin/console/pages/People';
import { Goods, Kitchen, MarketDetail as AdminMarketDetail, Markets as AdminMarkets, SellerDetail, Sellers } from './admin/console/pages/Catalogue';
import NotFound from './admin/console/pages/NotFound';
import { FreightQuote, OrderDetail as AdminOrderDetail, OrderList } from './admin/console/pages/Orders';
import Reports from './admin/console/pages/Reports';
import { Content, Disputes, DisputeDetail, GeneralSettings, Inbox, Pricing, Promotions, Reviews } from './admin/console/pages/Support';
import { BuyerAuth } from './buyer/auth';
import Buyer from './pages/Buyer';
import Onboarding from './pages/Onboarding';
import Splash from './pages/Splash';
import Start from './pages/Start';
import { SellerAuth } from './seller/auth';
import Shell from './seller/Shell';
import Analytics from './seller/pages/Analytics';
import Earnings from './seller/pages/Earnings';
import Inventory from './seller/pages/Inventory';
import Markets, { Compare, MarketDetail } from './seller/pages/Markets';
import Notifications from './seller/pages/Notifications';
import OrderDetail from './seller/pages/OrderDetail';
import Orders from './seller/pages/Orders';
import Overview from './seller/pages/Overview';
import ProductEdit from './seller/pages/ProductEdit';
import Storefront from './seller/pages/Storefront';

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Splash />} />
      <Route path="/onboarding" element={<Onboarding />} />
      <Route path="/start" element={<Start />} />
      <Route path="/buyer" element={<Buyer />} />
      <Route path="/buyer/signup" element={<BuyerAuth step="signup" />} />
      <Route path="/buyer/verify" element={<BuyerAuth step="verify" />} />
      <Route path="/buyer/password" element={<BuyerAuth step="password" />} />
      <Route path="/buyer/login" element={<BuyerAuth step="login" />} />
      <Route path="/buyer/forgot" element={<BuyerAuth step="forgot" />} />

      <Route path="/seller/signup" element={<SellerAuth step="signup" />} />
      <Route path="/seller/verify" element={<SellerAuth step="verify" />} />
      <Route path="/seller/store" element={<SellerAuth step="store" />} />
      <Route path="/seller/payouts" element={<SellerAuth step="payouts" />} />
      <Route path="/seller/review" element={<SellerAuth step="review" />} />
      <Route path="/seller/login" element={<SellerAuth step="login" />} />

      <Route path="/admin" element={<Navigate to="/admin/login" replace />} />
      <Route path="/admin/login" element={<AdminAuth step="login" />} />
      <Route path="/admin/forgot" element={<AdminAuth step="forgot" />} />
      <Route path="/admin/check-email" element={<AdminAuth step="check" />} />
      <Route path="/admin/reset" element={<AdminAuth step="reset" />} />
      <Route path="/admin/2fa" element={<AdminAuth step="twofa" />} />
      <Route path="/admin" element={<AdminShell />}>
        <Route path="dashboard" element={<AdminDashboard />} />
        <Route path="reports" element={<Reports />} />
        <Route path="account" element={<Account />} />
        <Route path="orders" element={<OrderList />} />
        <Route path="orders/:id" element={<AdminOrderDetail />} />
        <Route path="orders/:id/freight" element={<FreightQuote />} />
        <Route path="delivery" element={<Delivery />} />
        <Route path="kitchen" element={<Kitchen />} />
        <Route path="riders" element={<Riders />} />
        <Route path="chefs" element={<Chefs />} />
        <Route path="markets" element={<AdminMarkets />} />
        <Route path="markets/:id" element={<AdminMarketDetail />} />
        <Route path="goods" element={<Goods />} />
        <Route path="sellers" element={<Sellers />} />
        <Route path="sellers/:id" element={<SellerDetail />} />
        <Route path="customers" element={<Customers />} />
        <Route path="customers/:id" element={<CustomerDetail />} />
        <Route path="wholesale" element={<Wholesale />} />
        <Route path="payments" element={<Payments />} />
        <Route path="disputes" element={<Disputes />} />
        <Route path="disputes/:id" element={<DisputeDetail />} />
        <Route path="reviews" element={<Reviews />} />
        <Route path="support" element={<Inbox />} />
        <Route path="promotions" element={<Promotions />} />
        <Route path="content" element={<Content />} />
        <Route path="pricing" element={<Pricing />} />
        <Route path="settings" element={<GeneralSettings />} />
        <Route path="*" element={<NotFound />} />
      </Route>

      <Route path="/seller" element={<Shell />}>
        <Route index element={<Navigate to="dashboard" replace />} />
        <Route path="dashboard" element={<Overview />} />
        <Route path="orders" element={<Orders />} />
        <Route path="orders/:id" element={<OrderDetail />} />
        <Route path="inventory" element={<Inventory />} />
        <Route path="inventory/new" element={<ProductEdit />} />
        <Route path="inventory/:id" element={<ProductEdit />} />
        <Route path="storefront" element={<Storefront />} />
        <Route path="earnings" element={<Earnings />} />
        <Route path="analytics" element={<Analytics />} />
        <Route path="markets" element={<Markets />} />
        <Route path="markets/compare" element={<Compare />} />
        <Route path="markets/:name" element={<MarketDetail />} />
        <Route path="settings" element={<Notifications />} />
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
