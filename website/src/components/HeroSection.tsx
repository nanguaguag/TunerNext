import { useEffect, useRef, useState } from 'react';
import { motion } from 'framer-motion';
import { ArrowDown, Download, RotateCcw } from 'lucide-react';
import { GithubIcon } from './GithubIcon';
import { useInViewPause, useReducedMotion } from '../hooks/useInViewPause';
import type { Translations } from '../i18n/translations';

interface HeroSectionProps {
  t: Translations['hero'];
}

export function HeroSection({ t }: HeroSectionProps) {
  const { ref: sectionRef, isInView } = useInViewPause<HTMLElement>('100px');
  const reducedMotion = useReducedMotion();
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const mouseRef = useRef({ x: 0.5, y: 0.5 });

  // Tuning needle simulation state
  const [cents, setCents] = useState<number>(reducedMotion ? 0 : -18.4);
  const [freq, setFreq] = useState<number>(reducedMotion ? 440.0 : 435.34);
  const [isLocked, setIsLocked] = useState<boolean>(reducedMotion);
  const [pulseKey, setPulseKey] = useState<number>(0);
  const animStartRef = useRef<number>(performance.now());

  const triggerRepluck = () => {
    if (reducedMotion) return;
    setIsLocked(false);
    animStartRef.current = performance.now();
    setPulseKey((k) => k + 1);
  };

  // Damped spring convergence to 0.0 cents (A4 = 440.00 Hz)
  useEffect(() => {
    if (reducedMotion) {
      setCents(0);
      setFreq(440.0);
      setIsLocked(true);
      return;
    }

    let rafId = 0;
    const duration = 2300; // ms

    const tick = (now: number) => {
      const elapsed = now - animStartRef.current;
      const tNorm = Math.min(elapsed / duration, 1);

      if (tNorm < 1) {
        // Damped oscillation converging to 0
        const decay = Math.exp(-3.6 * tNorm);
        const osc = Math.cos(tNorm * Math.PI * 5.2) * -19.5 * decay;
        const currentCents = Number(osc.toFixed(1));
        const currentFreq = 440.0 * Math.pow(2, currentCents / 1200);
        setCents(currentCents);
        setFreq(Number(currentFreq.toFixed(2)));
        setIsLocked(Math.abs(currentCents) < 0.35 && tNorm > 0.85);
        rafId = requestAnimationFrame(tick);
      } else {
        setCents(0.0);
        setFreq(440.0);
        setIsLocked(true);
      }
    };

    rafId = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(rafId);
  }, [pulseKey, reducedMotion]);

  // Multi-harmonic sine wave background canvas
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let width = 0;
    let height = 0;

    const resize = () => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      width = canvas.clientWidth;
      height = canvas.clientHeight;
      canvas.width = width * dpr;
      canvas.height = height * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };

    resize();
    window.addEventListener('resize', resize);

    const harmonics = [
      { mult: 1, amp: 44, speed: 0.015, color: 'rgba(102, 187, 106, 0.34)', width: 1.8 },
      { mult: 2, amp: 24, speed: 0.024, color: 'rgba(25, 118, 210, 0.28)', width: 1.2 },
      { mult: 3, amp: 14, speed: 0.036, color: 'rgba(255, 255, 255, 0.12)', width: 1.0 },
      { mult: 5, amp: 7, speed: 0.052, color: 'rgba(102, 187, 106, 0.14)', width: 0.8 },
    ];

    let phase = 0;
    const draw = () => {
      ctx.clearRect(0, 0, width, height);

      const mx = mouseRef.current.x;
      const my = mouseRef.current.y;
      const freqMod = 0.85 + mx * 0.45;
      const ampMod = 0.75 + my * 0.5;
      const cy = height * 0.52;

      harmonics.forEach((h, idx) => {
        ctx.beginPath();
        ctx.strokeStyle = h.color;
        ctx.lineWidth = h.width;

        const step = 4;
        for (let x = 0; x <= width; x += step) {
          const nx = x / width;
          // Gaussian envelope so waves taper gracefully at edges
          const envelope = Math.exp(-Math.pow((nx - 0.5) * 2.1, 2));
          const y =
            cy +
            Math.sin(nx * Math.PI * 3.5 * h.mult * freqMod + phase * (idx + 1) * 0.7) *
              h.amp *
              ampMod *
              envelope;

          if (x === 0) ctx.moveTo(x, y);
          else ctx.lineTo(x, y);
        }
        ctx.stroke();
      });

      if (!reducedMotion && isInView) {
        phase += 0.025;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();

    return () => {
      window.removeEventListener('resize', resize);
      cancelAnimationFrame(rafId);
    };
  }, [isInView, reducedMotion]);

  const handleMouseMove = (e: React.MouseEvent<HTMLElement>) => {
    const rect = e.currentTarget.getBoundingClientRect();
    mouseRef.current = {
      x: (e.clientX - rect.left) / rect.width,
      y: (e.clientY - rect.top) / rect.height,
    };
  };

  // Needle angle mapped from [-50, +50] cents -> [-48deg, +48deg]
  const clampedCents = Math.max(-50, Math.min(50, cents));
  const needleAngle = (clampedCents / 50) * 48;

  return (
    <section
      id="hero"
      ref={sectionRef}
      onMouseMove={handleMouseMove}
      className="relative flex min-h-screen flex-col justify-between overflow-hidden pt-24 pb-12 acoustic-grid"
    >
      {/* Background Multi-Harmonic Canvas */}
      <canvas
        ref={canvasRef}
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 h-full w-full"
      />

      {/* Subtle radial vignette */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_50%_45%,rgba(102,187,106,0.08),rgba(7,8,10,0.88)_65%,#07080A_100%)]"
      />

      {/* Main Content */}
      <div className="relative z-10 mx-auto flex w-full max-w-6xl flex-1 flex-col items-center justify-center px-4 text-center sm:px-6">
        <motion.div
          initial={{ opacity: 0, y: 12 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.5 }}
          className="mb-6 inline-flex items-center gap-2 rounded-full border border-white/10 bg-[#101216]/90 px-3.5 py-1.5 text-xs font-medium text-zinc-300 backdrop-blur-md"
        >
          <span className="h-1.5 w-1.5 rounded-full bg-[#66BB6A] animate-pulse" />
          <span>{t.badge}</span>
        </motion.div>

        <motion.h1
          initial={{ opacity: 0, y: 18 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.08 }}
          className="max-w-4xl text-4xl font-bold tracking-tight text-white sm:text-6xl lg:text-7xl"
        >
          {t.titleLine1}
          <br />
          <span className="bg-gradient-to-r from-white via-zinc-200 to-[#66BB6A] bg-clip-text text-transparent">
            {t.titleLine2}
          </span>
        </motion.h1>

        {/* Precision Cents Dial */}
        <motion.div
          initial={{ opacity: 0, scale: 0.96 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 0.7, delay: 0.16 }}
          className="relative my-9 w-full max-w-md rounded-2xl border border-white/10 bg-[#0D0F13]/90 p-6 shadow-2xl backdrop-blur-xl"
        >
          {/* Lock Pulse Ring */}
          {isLocked && !reducedMotion && (
            <motion.div
              key={`pulse-${pulseKey}`}
              initial={{ opacity: 0.65, scale: 0.97 }}
              animate={{ opacity: 0, scale: 1.06 }}
              transition={{ duration: 1.1, ease: 'easeOut' }}
              className="pointer-events-none absolute inset-0 rounded-2xl border-2 border-[#66BB6A]"
            />
          )}

          {/* Top Status Bar */}
          <div className="mb-4 flex items-center justify-between text-[11px] font-mono">
            <span
              className={`inline-flex items-center gap-1.5 rounded px-2 py-0.5 ${
                isLocked
                  ? 'bg-[#66BB6A]/15 text-[#66BB6A]'
                  : 'bg-[#EF5350]/15 text-[#EF5350]'
              }`}
            >
              <span
                className={`h-1.5 w-1.5 rounded-full ${
                  isLocked ? 'bg-[#66BB6A]' : 'bg-[#EF5350]'
                }`}
              />
              {isLocked ? t.lockedLabel : t.detectingLabel}
            </span>

            <button
              type="button"
              onClick={triggerRepluck}
              title="Replay pickup convergence"
              className="inline-flex items-center gap-1 rounded border border-white/10 px-2 py-0.5 text-zinc-400 transition-colors hover:border-white/25 hover:text-white"
            >
              <RotateCcw className="h-3 w-3" />
              <span>Re-pluck</span>
            </button>
          </div>

          {/* SVG Cents Arc & Needle */}
          <div className="relative mx-auto h-36 w-full max-w-[320px]">
            <svg viewBox="0 0 320 150" className="h-full w-full overflow-visible">
              {/* Tolerance Band Highlight (-5 to +5 cents) */}
              <path
                d="M 145 28 A 120 120 0 0 1 175 28"
                fill="none"
                stroke="#66BB6A"
                strokeWidth="4"
                strokeOpacity="0.35"
              />

              {/* Scale Ticks */}
              {Array.from({ length: 21 }).map((_, i) => {
                const tickCents = (i - 10) * 5; // -50 to +50
                const angleRad = (((tickCents / 50) * 48 - 90) * Math.PI) / 180;
                const isMajor = tickCents % 25 === 0 || tickCents === 0;
                const rOuter = 122;
                const rInner = isMajor ? 108 : 114;
                const cx = 160;
                const cy = 148;
                const x1 = cx + rInner * Math.cos(angleRad);
                const y1 = cy + rInner * Math.sin(angleRad);
                const x2 = cx + rOuter * Math.cos(angleRad);
                const y2 = cy + rOuter * Math.sin(angleRad);

                return (
                  <g key={tickCents}>
                    <line
                      x1={x1}
                      y1={y1}
                      x2={x2}
                      y2={y2}
                      stroke={
                        tickCents === 0
                          ? '#66BB6A'
                          : Math.abs(tickCents) <= 5
                          ? 'rgba(102,187,106,0.6)'
                          : 'rgba(255,255,255,0.28)'
                      }
                      strokeWidth={tickCents === 0 ? 2.5 : isMajor ? 1.5 : 1}
                    />
                    {isMajor && (
                      <text
                        x={cx + 95 * Math.cos(angleRad)}
                        y={cy + 95 * Math.sin(angleRad)}
                        textAnchor="middle"
                        dominantBaseline="middle"
                        className="fill-zinc-500 font-mono text-[9px]"
                      >
                        {tickCents > 0 ? `+${tickCents}` : tickCents}
                      </text>
                    )}
                  </g>
                );
              })}

              {/* Dynamic Needle */}
              <g transform={`rotate(${needleAngle} 160 148)`}>
                <line
                  x1="160"
                  y1="148"
                  x2="160"
                  y2="34"
                  stroke={isLocked ? '#66BB6A' : '#EF5350'}
                  strokeWidth="2.5"
                  strokeLinecap="round"
                />
                <circle
                  cx="160"
                  cy="34"
                  r="3.5"
                  fill={isLocked ? '#66BB6A' : '#EF5350'}
                />
              </g>

              {/* Pivot */}
              <circle cx="160" cy="148" r="5" fill="#181A20" stroke="#66BB6A" strokeWidth="2" />
            </svg>
          </div>

          {/* Numeric Readout */}
          <div className="mt-1 flex items-baseline justify-center gap-4 font-mono tabular-nums">
            <span className="text-3xl font-bold text-white">A4</span>
            <span className="text-lg text-zinc-400">·</span>
            <span className="text-2xl font-semibold text-zinc-100">
              {freq.toFixed(2)} <span className="text-sm text-zinc-500">Hz</span>
            </span>
            <span className="text-lg text-zinc-400">·</span>
            <span
              className={`text-2xl font-semibold ${
                isLocked ? 'text-[#66BB6A]' : 'text-[#EF5350]'
              }`}
            >
              {cents > 0 ? `+${cents.toFixed(1)}` : cents.toFixed(1)}¢
            </span>
          </div>
        </motion.div>

        <motion.p
          initial={{ opacity: 0, y: 12 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.24 }}
          className="max-w-2xl text-sm leading-relaxed text-zinc-400 sm:text-base"
        >
          {t.subtitle}
        </motion.p>

        {/* CTAs */}
        <motion.div
          initial={{ opacity: 0, y: 12 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.3 }}
          className="mt-7 flex flex-wrap items-center justify-center gap-3.5"
        >
          <a
            href="#download"
            className="inline-flex items-center gap-2 rounded-xl bg-[#66BB6A] px-6 py-3 text-sm font-semibold text-[#051407] transition-all hover:bg-[#76c77a] hover:shadow-[0_0_28px_rgba(102,187,106,0.4)]"
          >
            <Download className="h-4 w-4" />
            <span>{t.ctaPrimary}</span>
          </a>
          <a
            href="https://github.com/huzongyao/tuner_flutter"
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-2 rounded-xl border border-white/15 bg-white/[0.04] px-6 py-3 text-sm font-medium text-white transition-colors hover:border-white/30 hover:bg-white/[0.08]"
          >
            <GithubIcon className="h-4 w-4" />
            <span>{t.ctaSecondary}</span>
          </a>
        </motion.div>

        {/* Codebase-verified Stats Strip */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ duration: 0.8, delay: 0.38 }}
          className="mt-12 grid w-full max-w-4xl grid-cols-2 divide-y divide-white/10 rounded-2xl border border-white/10 bg-[#0B0D11]/80 backdrop-blur-md sm:grid-cols-4 sm:divide-x sm:divide-y-0"
        >
          {[
            { val: t.stats.temperaments, sub: t.stats.temperamentsSub },
            { val: t.stats.instruments, sub: t.stats.instrumentsSub },
            { val: t.stats.engines, sub: t.stats.enginesSub },
            { val: t.stats.languages, sub: t.stats.languagesSub },
          ].map((stat, i) => (
            <div key={i} className="px-4 py-4 text-center">
              <div className="font-mono text-2xl font-bold text-white tabular-nums sm:text-3xl">
                {stat.val}
              </div>
              <div className="mt-1 text-xs text-zinc-400">{stat.sub}</div>
            </div>
          ))}
        </motion.div>
      </div>

      {/* Scroll Down Indicator */}
      <div className="relative z-10 mt-8 flex justify-center">
        <a
          href="#showcase"
          className="group inline-flex flex-col items-center gap-2 text-xs font-mono text-zinc-500 transition-colors hover:text-[#66BB6A]"
        >
          <span>{t.explore}</span>
          <ArrowDown className="h-4 w-4 animate-bounce" />
        </a>
      </div>
    </section>
  );
}
