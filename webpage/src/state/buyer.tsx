import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';

interface BuyerStore {
  name: string;
  email: string;
  signedIn: boolean;
  /** Signup details, carried through verification and password creation. */
  startSignup: (name: string, email: string) => void;
  /** Frontend only: any sign in works. */
  signIn: (email: string) => void;
  signOut: () => void;
}

const Ctx = createContext<BuyerStore | null>(null);

export function BuyerProvider({ children }: { children: ReactNode }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [signedIn, setSignedIn] = useState(false);

  const store = useMemo<BuyerStore>(
    () => ({
      name,
      email,
      signedIn,
      startSignup: (n, e) => {
        setName(n);
        setEmail(e);
      },
      signIn: (e) => {
        setEmail((x) => x || e);
        setSignedIn(true);
      },
      signOut: () => setSignedIn(false),
    }),
    [name, email, signedIn],
  );

  return <Ctx.Provider value={store}>{children}</Ctx.Provider>;
}

export function useBuyer(): BuyerStore {
  const v = useContext(Ctx);
  if (!v) throw new Error('useBuyer outside BuyerProvider');
  return v;
}
