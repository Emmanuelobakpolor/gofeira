import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import type { Order, OrderStatus, Product, SellerStatus } from './types';

interface Profile {
  ownerName: string;
  businessName: string;
  email: string;
  phone: string;
  market: string;
  categories: string[];
  bank: string;
  accountNumber: string;
}

const emptyProfile: Profile = {
  ownerName: '',
  businessName: '',
  email: '',
  phone: '',
  market: '',
  categories: [],
  bank: '',
  accountNumber: '',
};

const demoProfile: Profile = {
  ownerName: 'Kemi Adeyemi',
  businessName: 'Mama T’s Fresh Produce',
  email: 'kemi@mamats.example.com',
  phone: '803 456 7801',
  market: 'Mile 12 Market',
  categories: ['Tomatoes', 'Peppers', 'Onions'],
  bank: 'GTBank',
  accountNumber: '0123456789',
};

const seedOrders: Order[] = [
  {
    id: '#GF-20481',
    buyer: 'Tade Bakare',
    phone: '+234 802 555 0147',
    area: 'Ikeja',
    window: 'Today, 11:00 – 12:00',
    placed: '9 min ago',
    status: 'new',
    lines: [
      { name: 'Fresh tomatoes', quantity: '2 crates', price: 28000 },
      { name: 'Red peppers', quantity: '1 basket', price: 10000 },
    ],
  },
  {
    id: '#GF-20480',
    buyer: 'Chinedu Okoro',
    phone: '+234 803 555 0199',
    area: 'Yaba',
    window: 'Today, 12:00 – 13:00',
    placed: '22 min ago',
    status: 'new',
    lines: [{ name: 'Onions', quantity: '20 kg', price: 24000 }],
  },
  {
    id: '#GF-20479',
    buyer: 'Ngozi Eze',
    phone: '+234 805 555 0123',
    area: 'Surulere',
    window: 'Today, 10:00 – 11:00',
    placed: '1 hr ago',
    status: 'preparing',
    lines: [{ name: 'Onions', quantity: '10 kg', price: 14500 }],
  },
  {
    id: '#GF-20475',
    buyer: 'Samuel Obi',
    phone: '+234 807 555 0111',
    area: 'Ketu',
    window: 'Today, 09:00 – 10:00',
    placed: '2 hrs ago',
    status: 'ready',
    lines: [{ name: 'Red peppers', quantity: '1 basket', price: 9800 }],
  },
  {
    id: '#GF-20470',
    buyer: 'Amaka Dike',
    phone: '+234 809 555 0177',
    area: 'Lekki',
    window: 'Yesterday, 16:00 – 17:00',
    placed: 'Yesterday',
    status: 'delivered',
    lines: [{ name: 'Fresh tomatoes', quantity: '5 kg', price: 7500 }],
  },
];

const seedProducts: Product[] = [
  { id: 'p1', name: 'Fresh tomatoes', category: 'Tomatoes', unit: 'crate', price: 14000, stock: 4, listed: true, description: 'Firm, ripe Roma tomatoes picked this morning.', illustration: 'tomato' },
  { id: 'p2', name: 'Red peppers (tatashe)', category: 'Peppers', unit: 'basket', price: 10000, stock: 2, listed: true, description: 'Sweet red peppers, sorted by size.', illustration: 'pepper' },
  { id: 'p3', name: 'Onions', category: 'Onions', unit: 'kg', price: 1200, stock: 12, listed: true, description: 'Dry, well-cured onions.', illustration: 'onion' },
  { id: 'p4', name: 'Yam tubers', category: 'Yams', unit: 'tuber', price: 3500, stock: 40, listed: true, description: '', illustration: 'yam' },
  { id: 'p5', name: 'Palm oil (5 L)', category: 'Palm oil', unit: 'keg', price: 18000, stock: 0, listed: false, description: '', illustration: 'palm_oil' },
];

interface SellerStore {
  profile: Profile;
  status: SellerStatus;
  orders: Order[];
  products: Product[];
  firstName: string;
  ordersNeedingAction: number;
  register: (p: Pick<Profile, 'ownerName' | 'businessName' | 'email' | 'phone'>) => void;
  saveStore: (market: string, categories: string[]) => void;
  submitForReview: (bank: string, accountNumber: string) => void;
  /** Frontend only: the next status check approves. */
  checkStatus: () => void;
  signIn: (user?: { name: string; email: string }) => void;
  setOrderStatus: (id: string, status: OrderStatus) => void;
  saveProduct: (p: Product) => void;
  setListed: (id: string, listed: boolean) => void;
}

const Ctx = createContext<SellerStore | null>(null);

export function SellerProvider({ children }: { children: ReactNode }) {
  const [profile, setProfile] = useState<Profile>(emptyProfile);
  const [status, setStatus] = useState<SellerStatus>('onboarding');
  const [orders, setOrders] = useState<Order[]>(seedOrders);
  const [products, setProducts] = useState<Product[]>(seedProducts);

  const store = useMemo<SellerStore>(
    () => ({
      profile,
      status,
      orders,
      products,
      firstName: profile.ownerName.trim() ? profile.ownerName.trim().split(' ')[0] : 'there',
      ordersNeedingAction: orders.filter((o) => o.status === 'new').length,
      register: (p) => {
        setProfile({ ...emptyProfile, ...p });
        setStatus('onboarding');
      },
      saveStore: (market, categories) => setProfile((x) => ({ ...x, market, categories })),
      submitForReview: (bank, accountNumber) => {
        setProfile((x) => ({ ...x, bank, accountNumber }));
        setStatus('underReview');
      },
      checkStatus: () => setStatus((s) => (s === 'underReview' ? 'approved' : s)),
      signIn: (user) => {
        if (!profile.ownerName) {
          setProfile({
            ...demoProfile,
            ownerName: user?.name || demoProfile.ownerName,
            email: user?.email || demoProfile.email,
          });
          setStatus('approved');
        }
      },
      setOrderStatus: (id, s) =>
        setOrders((all) => all.map((o) => (o.id === id ? { ...o, status: s } : o))),
      saveProduct: (p) =>
        setProducts((all) =>
          all.some((x) => x.id === p.id) ? all.map((x) => (x.id === p.id ? p : x)) : [...all, p],
        ),
      setListed: (id, listed) =>
        setProducts((all) => all.map((p) => (p.id === id ? { ...p, listed } : p))),
    }),
    [profile, status, orders, products],
  );

  return <Ctx.Provider value={store}>{children}</Ctx.Provider>;
}

export function useSeller(): SellerStore {
  const v = useContext(Ctx);
  if (!v) throw new Error('useSeller outside SellerProvider');
  return v;
}
