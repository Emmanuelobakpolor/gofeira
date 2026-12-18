import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';

interface AdminStore {
  email: string;
  signedIn: boolean;
  /** Password accepted, waiting for the two-step code. */
  pending: boolean;
  /** Remember the email through the reset and two-step pages. */
  setEmail: (email: string) => void;
  /** Frontend only: any password works, then the code is asked for. */
  passwordAccepted: (email: string) => void;
  /** Called once the two-step code is right. */
  finishSignIn: () => void;
  signOut: () => void;
}

const Ctx = createContext<AdminStore | null>(null);

export function AdminProvider({ children }: { children: ReactNode }) {
  const [email, setEmail] = useState('');
  const [pending, setPending] = useState(false);
  const [signedIn, setSignedIn] = useState(false);

  const store = useMemo<AdminStore>(
    () => ({
      email,
      signedIn,
      pending,
      setEmail,
      passwordAccepted: (e) => {
        setEmail(e);
        setPending(true);
      },
      finishSignIn: () => {
        setPending(false);
        setSignedIn(true);
      },
      signOut: () => {
        setPending(false);
        setSignedIn(false);
      },
    }),
    [email, signedIn, pending],
  );

  return <Ctx.Provider value={store}>{children}</Ctx.Provider>;
}

export function useAdmin(): AdminStore {
  const v = useContext(Ctx);
  if (!v) throw new Error('useAdmin outside AdminProvider');
  return v;
}
