export type OrderStatus = 'new' | 'preparing' | 'ready' | 'delivered' | 'declined';

export const orderStatusLabel: Record<OrderStatus, string> = {
  new: 'New',
  preparing: 'Preparing',
  ready: 'Ready',
  delivered: 'Delivered',
  declined: 'Declined',
};

export interface OrderLine {
  name: string;
  quantity: string;
  price: number;
}

export interface Order {
  id: string;
  buyer: string;
  phone: string;
  area: string;
  window: string;
  placed: string;
  lines: OrderLine[];
  status: OrderStatus;
}

export const subtotal = (o: Order) => o.lines.reduce((s, l) => s + l.price, 0);
/** Gofeira keeps 5% of the goods value. */
export const fee = (o: Order) => Math.round(subtotal(o) * 0.05);
export const payout = (o: Order) => subtotal(o) - fee(o);

export interface Product {
  id: string;
  name: string;
  category: string;
  unit: string;
  price: number;
  stock: number;
  listed: boolean;
  description: string;
  illustration: string;
}

export const isLow = (p: Product) => p.stock > 0 && p.stock <= 5;
export const isOut = (p: Product) => p.stock === 0;

export type SellerStatus = 'onboarding' | 'underReview' | 'approved';
