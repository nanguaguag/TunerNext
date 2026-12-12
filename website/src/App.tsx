import { useEffect, useState } from 'react';
import Lenis from 'lenis';
import { Navbar } from './components/Navbar';
import { HeroSection } from './components/HeroSection';
import { StickyShowcaseSection } from './components/StickyShowcaseSection';
import { DspBentoSection } from './components/DspBentoSection';
import { TemperamentStretchSection } from './components/TemperamentStretchSection';
import { WorkflowMarqueeSection } from './components/WorkflowMarqueeSection';
import { FooterSection } from './components/FooterSection';
import { translations, type Locale } from './i18n/translations';
import { useReducedMotion } from './hooks/useInViewPause';

export function App() {
  const [locale, setLocale] = useState<Locale>('zh');
  const reducedMotion = useReducedMotion();

  useEffect(() => {
    if (reducedMotion) return;

    const lenis = new Lenis({
      duration: 1.15,
      easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
      smoothWheel: true,
    });

    let rafId = 0;
    const raf = (time: number) => {
      lenis.raf(time);
      rafId = requestAnimationFrame(raf);
    };
    rafId = requestAnimationFrame(raf);

    return () => {
      cancelAnimationFrame(rafId);
      lenis.destroy();
    };
  }, [reducedMotion]);

  const t = translations[locale];

  return (
    <div className="min-h-screen bg-[#07080A] text-[#F4F4F5] selection:bg-[#66BB6A]/30 selection:text-[#66BB6A]">
      <Navbar
        locale={locale}
        onToggleLocale={() => setLocale((prev) => (prev === 'zh' ? 'en' : 'zh'))}
        t={t.nav}
      />

      <main>
        <HeroSection t={t.hero} />
        <StickyShowcaseSection t={t.showcase} />
        <DspBentoSection t={t.dsp} />
        <TemperamentStretchSection t={t.temperaments} />
        <WorkflowMarqueeSection t={t.workflow} />
      </main>

      <FooterSection t={t.footer} />
    </div>
  );
}

export default App;
