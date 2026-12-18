import { useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';

interface Slide {
  image: string;
  fallback: string[];
  title: string;
  message: string;
}

const slides: Slide[] = [
  {
    image: '/img/seller-hero.webp',
    fallback: ['tomato', 'shopping_bag', 'pepper', 'jollof'],
    title: 'Fresh Groceries &\nReady-to-Eat Meals',
    message: 'Shop, package what you want and get it delivered to you in minutes.',
  },
  {
    image: '/img/buyer-hero.webp',
    fallback: ['small_chops', 'shopping_bag', 'crate'],
    title: 'Your groceries,\npacked with care.',
    message: 'Would you like your raw food packaged? Let us know.',
  },
];

/** Hero picture; swaps to illustrations until the real artwork is added. */
function Hero({ slide }: { slide: Slide }) {
  const [missing, setMissing] = useState(false);
  return (
    <div className="hero">
      <div className="shadow" />
      {missing ? (
        <div className="fallback">
          {slide.fallback.map((n) => (
            <img key={n} src={`/illustrations/${n}.svg`} alt="" />
          ))}
        </div>
      ) : (
        <img className="art" src={slide.image} alt="" onError={() => setMissing(true)} />
      )}
    </div>
  );
}

export default function Onboarding() {
  const navigate = useNavigate();
  const [page, setPage] = useState(0);
  const touchX = useRef<number | null>(null);

  const toStart = () => navigate('/start', { replace: true });
  const slide = slides[page];

  const onTouchEnd = (x: number) => {
    if (touchX.current == null) return;
    const dx = x - touchX.current;
    touchX.current = null;
    if (dx < -40) setPage((p) => Math.min(p + 1, slides.length - 1));
    if (dx > 40) setPage((p) => Math.max(p - 1, 0));
  };

  return (
    <div className="onb">
      <button className="skip" onClick={toStart}>
        Skip
      </button>
      <div
        className="hero-side"
        onTouchStart={(e) => (touchX.current = e.touches[0].clientX)}
        onTouchEnd={(e) => onTouchEnd(e.changedTouches[0].clientX)}
      >
        <Hero key={page} slide={slide} />
      </div>
      <div className="info">
        <div className="card">
          <h1>{slide.title}</h1>
          <p>{slide.message}</p>
          <div className="marker">
            {slides.map((_, i) => (
              <i key={i} className={i === page ? 'on' : ''} />
            ))}
          </div>
          <div className="stack">
            <button className="btn big block" onClick={toStart}>
              Continue to App
            </button>
            <button className="btn big block pale" onClick={() => navigate('/buyer/signup')}>
              Sign Up
            </button>
            {page < slides.length - 1 && (
              <button className="btn link" onClick={() => setPage(page + 1)}>
                Next
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
