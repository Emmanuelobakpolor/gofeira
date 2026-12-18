import { createContext, useCallback, useContext, useRef, useState, type ReactNode } from 'react';

type ToastKind = 'info' | 'success' | 'error';

interface ConfirmOptions {
  title: string;
  message: string;
  confirmLabel: string;
  cancelLabel?: string;
  icon?: string;
  danger?: boolean;
}

interface Feedback {
  toast: (message: string, kind?: ToastKind) => void;
  confirm: (options: ConfirmOptions) => Promise<boolean>;
}

const Ctx = createContext<Feedback | null>(null);

/** Toasts and confirm dialogs, available anywhere in the app. */
export function FeedbackProvider({ children }: { children: ReactNode }) {
  const [toastState, setToast] = useState<{ message: string; kind: ToastKind } | null>(null);
  const [dialog, setDialog] = useState<(ConfirmOptions & { resolve: (v: boolean) => void }) | null>(null);
  const timer = useRef<number | undefined>(undefined);

  const toast = useCallback((message: string, kind: ToastKind = 'info') => {
    window.clearTimeout(timer.current);
    setToast({ message, kind });
    timer.current = window.setTimeout(() => setToast(null), 3000);
  }, []);

  const confirm = useCallback(
    (options: ConfirmOptions) => new Promise<boolean>((resolve) => setDialog({ ...options, resolve })),
    [],
  );

  const close = (value: boolean) => {
    dialog?.resolve(value);
    setDialog(null);
  };

  return (
    <Ctx.Provider value={{ toast, confirm }}>
      {children}
      {toastState && (
        <div className={`toast ${toastState.kind}`} role="status">
          {toastState.message}
        </div>
      )}
      {dialog && (
        <div className="modal-back" onClick={() => close(false)}>
          <div className="modal" role="dialog" aria-modal onClick={(e) => e.stopPropagation()}>
            <div className="ico">{dialog.icon ?? '!'}</div>
            <h3>{dialog.title}</h3>
            <p>{dialog.message}</p>
            <div className="actions">
              <button className={`btn ${dialog.danger ? 'danger' : ''}`} onClick={() => close(true)}>
                {dialog.confirmLabel}
              </button>
              <button className="btn outlined" onClick={() => close(false)}>
                {dialog.cancelLabel ?? 'Cancel'}
              </button>
            </div>
          </div>
        </div>
      )}
    </Ctx.Provider>
  );
}

export function useFeedback(): Feedback {
  const v = useContext(Ctx);
  if (!v) throw new Error('useFeedback outside FeedbackProvider');
  return v;
}
