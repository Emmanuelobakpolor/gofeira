/** Frontend-only sample data for the admin console. */

export const CITIES = ['All cities', 'Lagos', 'Abuja', 'Ibadan'];

export interface OrderRow {
  id: string;
  customer: string;
  market: string;
  mode: 'Retail' | 'Wholesale';
  services: string[];
  window: string;
  total: number;
  status: string;
}

export const ORDERS: OrderRow[] = [
  { id: 'GF-20481', customer: 'Tunde Bakare', market: 'Ikeja Central Market', mode: 'Wholesale', services: ['Cleaning', 'Cook'], window: 'Today, 2–4 PM', total: 90500, status: 'Packing' },
  { id: 'GF-20480', customer: 'Amaka Obi', market: 'Yaba Market', mode: 'Retail', services: ['Cleaning'], window: 'Today, 12–2 PM', total: 18200, status: 'Out for delivery' },
  { id: 'GF-20479', customer: 'Segun Adeyemi', market: 'Mile 12', mode: 'Retail', services: [], window: 'Today, 4–6 PM', total: 9400, status: 'Confirmed' },
  { id: 'GF-20478', customer: 'Ngozi Eze', market: 'Ikeja Central Market', mode: 'Retail', services: ['Cook'], window: 'Tomorrow, 10–12', total: 27800, status: 'Pending' },
  { id: 'GF-20477', customer: 'Balarabe Foods Ltd', market: 'Wuse Market', mode: 'Wholesale', services: ['Freight'], window: 'Tomorrow, 8–10', total: 248500, status: 'Pending' },
  { id: 'GF-20476', customer: 'Chioma Nnadi', market: 'Yaba Market', mode: 'Retail', services: [], window: 'Yesterday', total: 12600, status: 'Delivered' },
  { id: 'GF-20475', customer: 'Ibrahim Musa', market: 'Mile 12', mode: 'Retail', services: ['Cleaning'], window: 'Yesterday', total: 15900, status: 'Delivered' },
  { id: 'GF-20474', customer: 'Lagos Event Caterers', market: 'Mile 12', mode: 'Wholesale', services: ['Freight', 'Cleaning'], window: 'Yesterday', total: 184000, status: 'Cancelled' },
];

export const ORDER_STEPS = ['Confirmed', 'Packing', 'Cleaning', 'Out for delivery', 'Delivered'];

export const ORDER_ITEMS = [
  { name: 'Fresh Roma tomatoes', unit: 'Basket · 12 kg', qty: 2, price: 24000 },
  { name: 'Premium long grain rice', unit: 'Bag · 25 kg', qty: 1, price: 38500 },
];

export const RIDERS = [
  { name: 'Ibrahim Yusuf', phone: '0803 112 4401', zone: 'Ikeja', active: 2, today: 14, rating: 4.9, status: 'Active' },
  { name: 'Seun Adeyanju', phone: '0802 336 9012', zone: 'Yaba', active: 1, today: 11, rating: 4.8, status: 'Active' },
  { name: 'Kunle Bamidele', phone: '0809 874 5523', zone: 'Surulere', active: 1, today: 9, rating: 4.7, status: 'Active' },
  { name: 'Femi Ogunbiyi', phone: '0816 221 0098', zone: 'Mile 12', active: 0, today: 6, rating: 4.6, status: 'Off duty' },
  { name: 'Chidi Eze', phone: '0807 552 7714', zone: 'Ikeja', active: 0, today: 0, rating: 4.4, status: 'Pending' },
];

export const CHEFS = [
  { name: 'Chef Ngozi', area: 'Ikeja' },
  { name: 'Chef Bayo', area: 'Yaba' },
  { name: 'Chef Eze', area: 'Surulere' },
];

export interface Market {
  id: string;
  name: string;
  city: string;
  area: string;
  sellers: number;
  goods: number;
  status: string;
  fee: number;
}

export const MARKETS: Market[] = [
  { id: 'ikeja-central', name: 'Ikeja Central Market', city: 'Lagos', area: 'Ikeja', sellers: 48, goods: 612, status: 'Live', fee: 1500 },
  { id: 'yaba', name: 'Yaba Market', city: 'Lagos', area: 'Yaba', sellers: 36, goods: 480, status: 'Live', fee: 1200 },
  { id: 'mile-12', name: 'Mile 12 Market', city: 'Lagos', area: 'Kosofe', sellers: 62, goods: 840, status: 'Live', fee: 1800 },
  { id: 'wuse', name: 'Wuse Market', city: 'Abuja', area: 'Wuse', sellers: 28, goods: 390, status: 'Live', fee: 2000 },
  { id: 'bodija', name: 'Bodija Market', city: 'Ibadan', area: 'Bodija', sellers: 19, goods: 230, status: 'Coming soon', fee: 1400 },
  { id: 'gwarinpa', name: 'Gwarinpa Market', city: 'Abuja', area: 'Gwarinpa', sellers: 0, goods: 0, status: 'Not started', fee: 0 },
];

export interface Good {
  name: string;
  emoji: string;
  category: string;
  units: string;
  retail: number;
  wholesale: number | null;
  stock: string;
  status: string;
}

export const GOODS: Good[] = [
  { name: 'Fresh Roma tomatoes', emoji: '🍅', category: 'Vegetables', units: 'Basket · Kg', retail: 2000, wholesale: 24000, stock: 'In stock', status: 'Live' },
  { name: 'Premium long grain rice', emoji: '🌾', category: 'Grains', units: 'Bag · Kg', retail: 1540, wholesale: 38500, stock: 'In stock', status: 'Live' },
  { name: 'Fresh spinach', emoji: '🥬', category: 'Vegetables', units: 'Bunch', retail: 500, wholesale: null, stock: 'Low stock', status: 'Live' },
  { name: 'Cucumbers', emoji: '🥒', category: 'Vegetables', units: 'Kg · Crate', retail: 1000, wholesale: 15000, stock: 'In stock', status: 'Live' },
  { name: 'Aubergine', emoji: '🍆', category: 'Vegetables', units: 'Kg', retail: 1800, wholesale: null, stock: 'Out of stock', status: 'Draft' },
  { name: 'Cherry tomatoes', emoji: '🍒', category: 'Vegetables', units: 'Kg · Crate', retail: 2400, wholesale: 28000, stock: 'In stock', status: 'Live' },
];

export const CATEGORIES = [
  { name: 'Vegetables', sub: 'Fresh, leafy and fruiting', emoji: '🥬', goods: 86, markets: 6, on: true },
  { name: 'Grains', sub: 'Rice, beans, millet', emoji: '🌾', goods: 42, markets: 6, on: true },
  { name: 'Tubers', sub: 'Yam, potato, cassava', emoji: '🍠', goods: 31, markets: 5, on: true },
  { name: 'Meat & fish', sub: 'Fresh and frozen', emoji: '🐟', goods: 58, markets: 4, on: true },
  { name: 'Peppers & spices', sub: 'Fresh and dried', emoji: '🌶', goods: 37, markets: 6, on: false },
];

export const SELLERS = [
  { id: 'mama-t', name: 'Mama T’s Fresh Produce', market: 'Ikeja Central', goods: 48, orders: 312, rating: 4.9, payout: 1350000, status: 'Active' },
  { id: 'agro-central', name: 'Agro Central Foods', market: 'Mile 12', goods: 36, orders: 244, rating: 4.7, payout: 920000, status: 'Active' },
  { id: 'oluwa', name: 'Oluwa Farm Fresh', market: 'Yaba', goods: 22, orders: 130, rating: 4.5, payout: 410000, status: 'Pending' },
  { id: 'north', name: 'Northern Grains Co.', market: 'Wuse', goods: 18, orders: 96, rating: 4.3, payout: 280000, status: 'Active' },
  { id: 'dele', name: 'Dele’s Stall', market: 'Bodija', goods: 9, orders: 12, rating: 3.9, payout: 0, status: 'Review' },
];

export const CUSTOMERS = [
  { id: 'tunde', name: 'Tunde Bakare', email: 'tunde@bakare.ng', orders: 18, spent: 412000, mode: 'Wholesale', last: 'Today', status: 'Active' },
  { id: 'amaka', name: 'Amaka Obi', email: 'amaka@mail.com', orders: 9, spent: 96500, mode: 'Retail', last: 'Today', status: 'Active' },
  { id: 'balarabe', name: 'Balarabe Foods Ltd', email: 'orders@balarabe.ng', orders: 7, spent: 1240000, mode: 'Wholesale', last: '2 days ago', status: 'Active' },
  { id: 'segun', name: 'Segun Adeyemi', email: 'segun@mail.com', orders: 4, spent: 38400, mode: 'Retail', last: '1 week ago', status: 'Active' },
  { id: 'ngozi', name: 'Ngozi Eze', email: 'ngozi@mail.com', orders: 2, spent: 19600, mode: 'Retail', last: '1 week ago', status: 'Blocked' },
  { id: 'chioma', name: 'Chioma Nnadi', email: 'chioma@mail.com', orders: 11, spent: 120400, mode: 'Retail', last: 'Yesterday', status: 'Active' },
];

export const WHOLESALE = [
  { name: 'Mama Put Kitchens', owner: 'Hauwa Garba', cac: 'RC 1204411', requested: 'Today', volume: 'Up to 2 t/mo', status: 'Pending' },
  { name: 'Lagos Event Caterers', owner: 'Yinka Falade', cac: 'RC 0987123', requested: 'Yesterday', volume: 'Up to 5 t/mo', status: 'Pending' },
  { name: 'Yaba Fresh Traders', owner: 'Ade Bello', cac: 'BN 3321009', requested: '3 days ago', volume: 'Up to 1 t/mo', status: 'Review' },
  { name: 'Balarabe Foods Ltd', owner: 'Tunde Bakare', cac: 'RC 0441290', requested: '2 weeks ago', volume: 'Up to 10 t/mo', status: 'Approved' },
];

export const WHOLESALE_PRICES = [
  { name: 'Premium long grain rice', emoji: '🌾', unit: 'Bag · 25 kg', min: 5, price: 38500, tier: 36000 },
  { name: 'Fresh Roma tomatoes', emoji: '🍅', unit: 'Basket · 12 kg', min: 10, price: 24000, tier: 22000 },
  { name: 'Cucumbers', emoji: '🥒', unit: 'Crate · 20 kg', min: 8, price: 15000, tier: 14000 },
  { name: 'Cherry tomatoes', emoji: '🍒', unit: 'Crate · 10 kg', min: 6, price: 28000, tier: 26000 },
];

export const TRANSACTIONS = [
  { ref: 'PAY-88421', order: 'GF-20481', customer: 'Tunde Bakare', method: 'Card', amount: 62500, status: 'Paid', date: 'Today' },
  { ref: 'PAY-88420', order: 'GF-20480', customer: 'Amaka Obi', method: 'Transfer', amount: 18200, status: 'Paid', date: 'Today' },
  { ref: 'PAY-88419', order: 'GF-20478', customer: 'Ngozi Eze', method: 'Card', amount: 27800, status: 'Pending', date: 'Today' },
  { ref: 'PAY-88418', order: 'GF-20477', customer: 'Balarabe Foods Ltd', method: 'Transfer', amount: 248500, status: 'Pending', date: 'Yesterday' },
  { ref: 'PAY-88417', order: 'GF-20474', customer: 'Lagos Event Caterers', method: 'Card', amount: 184000, status: 'Refunded', date: 'Yesterday' },
  { ref: 'PAY-88416', order: 'GF-20473', customer: 'Idris Lawal', method: 'Card', amount: 9100, status: 'Failed', date: 'Yesterday' },
];

export const PAYOUTS = [
  { seller: 'Mama T’s Fresh Produce', market: 'Ikeja Central', period: '16–22 Oct', orders: 41, gross: 380000, fee: 19000, payout: 361000, status: 'Pending' },
  { seller: 'Agro Central Foods', market: 'Mile 12', period: '16–22 Oct', orders: 33, gross: 295000, fee: 14750, payout: 280250, status: 'Pending' },
  { seller: 'Oluwa Farm Fresh', market: 'Yaba', period: '16–22 Oct', orders: 17, gross: 120000, fee: 6000, payout: 114000, status: 'Pending' },
  { seller: 'Northern Grains Co.', market: 'Wuse', period: '9–15 Oct', orders: 12, gross: 96000, fee: 4800, payout: 91200, status: 'Paid' },
];

export const REFUNDS = [
  { order: 'GF-20474', customer: 'Lagos Event Caterers', amount: 184000, reason: 'Order cancelled', date: 'Yesterday', status: 'Released' },
  { order: 'GF-20466', customer: 'Amaka Obi', amount: 3600, reason: 'Missing item', date: '3 days ago', status: 'Released' },
  { order: 'GF-20459', customer: 'Chioma Nnadi', amount: 5200, reason: 'Poor quality', date: '5 days ago', status: 'Pending' },
];

export const DISPUTES = [
  { id: 'D-512', order: 'GF-20470', customer: 'Amaka Obi', reason: 'Missing item', amount: 3600, opened: 'Today', owner: 'Support', status: 'Open' },
  { id: 'D-511', order: 'GF-20462', customer: 'Segun Adeyemi', reason: 'Poor quality', amount: 8200, opened: 'Yesterday', owner: 'Tobi', status: 'Investigating' },
  { id: 'D-509', order: 'GF-20455', customer: 'Ngozi Eze', reason: 'Late delivery', amount: 2500, opened: '3 days ago', owner: 'Support', status: 'Open' },
  { id: 'D-503', order: 'GF-20431', customer: 'Idris Lawal', reason: 'Wrong item', amount: 4100, opened: 'Last week', owner: 'Tobi', status: 'Resolved' },
];

export const REVIEWS = [
  { customer: 'Tunde Bakare', item: 'Jollof Rice & Chicken', rating: 5, text: 'Not your typical, great packing!', date: 'Today', status: 'Published' },
  { customer: 'Amaka Obi', item: 'Fresh tomatoes', rating: 4, text: 'Fresh and well cleaned.', date: 'Today', status: 'Published' },
  { customer: 'Segun Adeyemi', item: 'Epua & Pounded Yam', rating: 2, text: 'Not good, arrived cold and late.', date: 'Yesterday', status: 'Flagged' },
  { customer: 'Ngozi Eze', item: 'Premium rice 25kg', rating: 5, text: 'Great price for the quality.', date: '2 days ago', status: 'Published' },
];

export const PROMOS = [
  { code: 'FRESH10', discount: '10% off', applies: 'Retail', uses: 218, ends: '30 Nov', status: 'Active' },
  { code: 'BULK5K', discount: '₦5,000 off', applies: 'Wholesale', uses: 41, ends: '15 Dec', status: 'Active' },
  { code: 'WELCOME', discount: 'Free delivery', applies: 'First order', uses: 560, ends: '—', status: 'Active' },
  { code: 'OCTFEAST', discount: '15% off', applies: 'Kitchen', uses: 87, ends: '31 Oct', status: 'Ended' },
];

export const THREADS = [
  { id: 1, name: 'Amaka Obi', last: 'My order never arrived', time: '2m', unread: true, msgs: [['them', 'Hello, my order GF-20470 never arrived.'], ['me', 'Sorry about that Amaka. Checking with the rider now.']] },
  { id: 2, name: 'Tunde Bakare', last: 'Can I change my window?', time: '1h', unread: true, msgs: [['them', 'Can I change my delivery window to 4–6 PM?']] },
  { id: 3, name: 'Ngozi Eze', last: 'Thanks for the refund', time: '1d', unread: false, msgs: [['them', 'Thanks for the refund!']] },
  { id: 4, name: 'Balarabe Foods', last: 'Need a freight quote', time: '2d', unread: false, msgs: [['them', 'Please send a freight quote for GF-20477.']] },
];

export const BANNERS = [
  { name: 'Real food. Really fresh.', placement: 'Home hero', audience: 'All', status: 'Live' },
  { name: 'Cuisine Kitchen', placement: 'Home', audience: 'Retail', status: 'Live' },
  { name: 'Buy in bulk, save more', placement: 'Wholesale', audience: 'Wholesale', status: 'Live' },
  { name: 'Weekend fresh deals', placement: 'Home', audience: 'All', status: 'Scheduled' },
];

export const MEALS = [
  { name: 'Jollof Rice & Chicken', cat: 'Lunch', price: 4500, limit: 40, left: 12, ready: '12:30 PM', status: 'Live' },
  { name: 'Egusi & Pounded Yam', cat: 'Lunch', price: 5200, limit: 30, left: 4, ready: '1:00 PM', status: 'Low stock' },
  { name: 'Fried Rice & Turkey', cat: 'Dinner', price: 5800, limit: 25, left: 0, ready: '6:30 PM', status: 'Sold out' },
  { name: 'Beans & Plantain', cat: 'Breakfast', price: 2800, limit: 30, left: 18, ready: '8:00 AM', status: 'Live' },
  { name: 'Okazi & Semo', cat: 'Dinner', price: 5500, limit: 20, left: 20, ready: '7:00 PM', status: 'Draft' },
];

export const ACTIVITY = [
  { when: 'Today, 09:41', action: 'Signed in', target: '—', device: 'Chrome · Lagos' },
  { when: 'Today, 09:20', action: 'Approved wholesale account', target: 'Balarabe Foods', device: 'Chrome · Lagos' },
  { when: 'Yesterday, 17:02', action: 'Changed delivery fee', target: 'Mile 12 · ₦1,800', device: 'Chrome · Lagos' },
  { when: 'Yesterday, 11:45', action: 'Issued refund', target: 'GF-20466 · ₦3,600', device: 'Safari · iPhone' },
  { when: 'Mon, 08:10', action: 'Took market offline', target: 'Bodija Market', device: 'Chrome · Lagos' },
];

export const NOTIFICATIONS = [
  { title: '3 orders need riders', note: 'Dispatch is waiting', time: '2m', unread: true, to: '/admin/delivery' },
  { title: 'New wholesale application', note: 'Mama Put Kitchens', time: '20m', unread: true, to: '/admin/wholesale' },
  { title: 'Dispute D-512 opened', note: 'Missing item · ₦3,600', time: '1h', unread: true, to: '/admin/disputes' },
  { title: 'Payout run due', note: 'Friday, 16 Oct', time: '3h', unread: false, to: '/admin/payments' },
  { title: 'Ikeja Central back online', note: 'Market is live again', time: '1d', unread: false, to: '/admin/markets' },
];
