import { useEffect, useRef } from 'react';
import { useScroll } from 'framer-motion';
import { Download, Scale, ShieldCheck } from 'lucide-react';
import { GithubIcon } from './GithubIcon';
import { useInViewPause, useReducedMotion } from '../hooks/useInViewPause';
import type { Translations } from '../i18n/translations';

interface FooterSectionProps {
  t: Translations['footer'];
}

export function FooterSection({ t }: FooterSectionProps) {
  const { ref: footerRef, isInView } = useInViewPause<HTMLElement>('100px');
  const reducedMotion = useReducedMotion();
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const { scrollYProgress } = useScroll({
    target: footerRef,
    offset: ['start end', 'end end'],
  });

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let phase = 0;

    const resize = () => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      canvas.width = canvas.clientWidth * dpr;
      canvas.height = canvas.clientHeight * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };
    resize();
    window.addEventListener('resize', resize);

    const draw = () => {
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      ctx.clearRect(0, 0, w, h);

      // Wave attenuates to a calm flat zero-cent line as user scrolls to the bottom
      const progress = scrollYProgress.get();
      const attenuation = reducedMotion ? 0 : Math.max(0.02, 1 - progress * 0.98);
      const midY = h * 0.5;

      ctx.beginPath();
      ctx.strokeStyle = 'rgba(102, 187, 106, 0.55)';
      ctx.lineWidth = 1.8;

      for (let x = 0; x <= w; x += 3) {
        const nx = x / w;
        const env = Math.sin(nx * Math.PI);
        const y =
          midY + Math.sin(nx * Math.PI * 6 + phase) * 26 * attenuation * env;
        if (x === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();

      if (!reducedMotion && isInView) {
        phase += 0.03;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();
    return () => {
      window.removeEventListener('resize', resize);
      cancelAnimationFrame(rafId);
    };
  }, [isInView, reducedMotion, scrollYProgress]);

  return (
    <footer
      id="download"
      ref={footerRef}
      className="relative border-t border-white/10 bg-[#050608] pt-20 pb-12"
    >
      <div className="mx-auto max-w-5xl px-4 text-center sm:px-6">
        {/* Calming Wave Canvas */}
        <canvas ref={canvasRef} className="mx-auto mb-10 h-20 w-full max-w-3xl" />

        <h2 className="text-3xl font-bold tracking-tight text-white sm:text-5xl">
          {t.title}
        </h2>
        <p className="mx-auto mt-4 max-w-xl text-sm leading-relaxed text-zinc-400 sm:text-base">
          {t.subtitle}
        </p>

        {/* Action Buttons */}
        <div className="mt-8 flex flex-wrap items-center justify-center gap-3.5">
          <a
            href="https://github.com/huzongyao/tuner_flutter/releases"
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-2 rounded-xl bg-[#66BB6A] px-6 py-3 text-sm font-semibold text-[#051407] transition-all hover:bg-[#76c77a] hover:shadow-[0_0_28px_rgba(102,187,106,0.35)]"
          >
            <Download className="h-4 w-4" />
            <span>{t.download}</span>
          </a>
          <a
            href="https://github.com/huzongyao/tuner_flutter"
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-2 rounded-xl border border-white/15 bg-white/[0.04] px-6 py-3 text-sm font-medium text-white transition-colors hover:border-white/30 hover:bg-white/[0.08]"
          >
            <GithubIcon className="h-4 w-4" />
            <span>{t.github}</span>
          </a>
        </div>

        {/* Metadata Strip */}
        <div className="mt-16 flex flex-wrap items-center justify-between gap-4 border-t border-white/10 pt-8 font-mono text-xs text-zinc-500">
          <div className="flex items-center gap-4">
            <span className="inline-flex items-center gap-1.5">
              <Scale className="h-3.5 w-3.5 text-[#66BB6A]" />
              {t.license}
            </span>
            <span className="inline-flex items-center gap-1.5">
              <ShieldCheck className="h-3.5 w-3.5 text-[#64B5F6]" />
              {t.version}
            </span>
          </div>
          <div>{t.builtWith}</div>
        </div>
      </div>
    </footer>
  );
}
