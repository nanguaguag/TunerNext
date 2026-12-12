import { useEffect, useRef, useState } from 'react';
import {
  AnimatePresence,
  motion,
  useMotionValue,
  useMotionValueEvent,
  useScroll,
  useSpring,
} from 'framer-motion';
import { Activity, CheckCircle2, Music2 } from 'lucide-react';
import { useInViewPause, useReducedMotion } from '../hooks/useInViewPause';
import type { Translations } from '../i18n/translations';

interface StickyShowcaseSectionProps {
  t: Translations['showcase'];
}

export function StickyShowcaseSection({ t }: StickyShowcaseSectionProps) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const { ref: inViewRef, isInView } = useInViewPause<HTMLDivElement>('120px');
  const reducedMotion = useReducedMotion();

  const [activeMode, setActiveMode] = useState<'instrument' | 'scientific'>('instrument');
  const [manualOverride, setManualOverride] = useState<'instrument' | 'scientific' | null>(null);

  const { scrollYProgress } = useScroll({
    target: containerRef,
    offset: ['start start', 'end end'],
  });

  useMotionValueEvent(scrollYProgress, 'change', (latest) => {
    if (manualOverride) return;
    setActiveMode(latest > 0.45 ? 'scientific' : 'instrument');
  });

  const displayMode = manualOverride ?? activeMode;

  // 3D Tilt parallax for simulator
  const tiltX = useMotionValue(0);
  const tiltY = useMotionValue(0);
  const smoothTiltX = useSpring(tiltX, { stiffness: 180, damping: 24 });
  const smoothTiltY = useSpring(tiltY, { stiffness: 180, damping: 24 });

  const handleDeviceMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    if (reducedMotion) return;
    const rect = e.currentTarget.getBoundingClientRect();
    const nx = (e.clientX - rect.left) / rect.width - 0.5;
    const ny = (e.clientY - rect.top) / rect.height - 0.5;
    tiltY.set(nx * 10);
    tiltX.set(-ny * 10);
  };

  const handleDeviceMouseLeave = () => {
    tiltX.set(0);
    tiltY.set(0);
  };

  return (
    <section
      id="showcase"
      ref={containerRef}
      className="relative border-t border-white/10 bg-[#080A0E] py-20 lg:py-28"
    >
      <div ref={inViewRef} className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        {/* Section Header */}
        <div className="mb-14 max-w-3xl">
          <div className="mb-3 font-mono text-xs font-semibold tracking-widest text-[#66BB6A]">
            {t.eyebrow}
          </div>
          <h2 className="text-3xl font-bold tracking-tight text-white sm:text-5xl">
            {t.title}
          </h2>
          <p className="mt-4 text-base leading-relaxed text-zinc-400">
            {t.subtitle}
          </p>
        </div>

        {/* Sticky Grid */}
        <div className="grid grid-cols-1 gap-12 lg:grid-cols-12 lg:items-start">
          {/* Left Narrative Column */}
          <div className="space-y-16 lg:col-span-5 lg:space-y-[38vh] lg:py-16">
            {/* Stage A */}
            <motion.div
              onViewportEnter={() => !manualOverride && setActiveMode('instrument')}
              viewport={{ amount: 0.5 }}
              className={`rounded-2xl border p-6 transition-colors duration-300 ${
                displayMode === 'instrument'
                  ? 'border-[#66BB6A]/40 bg-[#101319]'
                  : 'border-white/10 bg-[#0C0E12]/60 opacity-70'
              }`}
            >
              <span className="inline-block rounded bg-[#66BB6A]/15 px-2.5 py-1 font-mono text-[11px] font-semibold text-[#66BB6A]">
                {t.modeA.tag}
              </span>
              <h3 className="mt-4 text-2xl font-bold text-white">{t.modeA.title}</h3>
              <p className="mt-3 text-sm leading-relaxed text-zinc-400">
                {t.modeA.desc}
              </p>
              <ul className="mt-5 space-y-2.5">
                {t.modeA.bullets.map((b, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-zinc-300">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[#66BB6A]" />
                    <span>{b}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            {/* Stage B */}
            <motion.div
              onViewportEnter={() => !manualOverride && setActiveMode('scientific')}
              viewport={{ amount: 0.5 }}
              className={`rounded-2xl border p-6 transition-colors duration-300 ${
                displayMode === 'scientific'
                  ? 'border-[#1976D2]/60 bg-[#101319]'
                  : 'border-white/10 bg-[#0C0E12]/60 opacity-70'
              }`}
            >
              <span className="inline-block rounded bg-[#1976D2]/20 px-2.5 py-1 font-mono text-[11px] font-semibold text-[#64B5F6]">
                {t.modeB.tag}
              </span>
              <h3 className="mt-4 text-2xl font-bold text-white">{t.modeB.title}</h3>
              <p className="mt-3 text-sm leading-relaxed text-zinc-400">
                {t.modeB.desc}
              </p>
              <ul className="mt-5 space-y-2.5">
                {t.modeB.bullets.map((b, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-zinc-300">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[#64B5F6]" />
                    <span>{b}</span>
                  </li>
                ))}
              </ul>
            </motion.div>
          </div>

          {/* Right Sticky Simulator Column */}
          <div className="lg:sticky lg:top-24 lg:col-span-7">
            <div style={{ perspective: 1200 }}>
              <motion.div
                onMouseMove={handleDeviceMouseMove}
                onMouseLeave={handleDeviceMouseLeave}
                style={{
                  rotateX: smoothTiltX,
                  rotateY: smoothTiltY,
                  transformStyle: 'preserve-3d',
                }}
                className="relative overflow-hidden rounded-3xl border border-white/15 bg-[#0D0F14] p-5 shadow-[0_24px_80px_rgba(0,0,0,0.65)] sm:p-6"
              >
                {/* Simulator Top Bar */}
                <div className="mb-5 flex flex-wrap items-center justify-between gap-3 border-b border-white/10 pb-4">
                  <div className="flex items-center gap-2.5">
                    <div className="flex gap-1.5">
                      <span className="h-2.5 w-2.5 rounded-full bg-zinc-700" />
                      <span className="h-2.5 w-2.5 rounded-full bg-zinc-700" />
                      <span className="h-2.5 w-2.5 rounded-full bg-zinc-700" />
                    </div>
                    <span className="font-mono text-xs text-zinc-400">
                      tunerNext · {t.device.guitarLabel}
                    </span>
                  </div>

                  {/* Interactive Mode Toggle */}
                  <div className="inline-flex rounded-lg border border-white/10 bg-[#07080A] p-0.5 font-mono text-xs">
                    <button
                      type="button"
                      onClick={() =>
                        setManualOverride(
                          manualOverride === 'instrument' ? null : 'instrument'
                        )
                      }
                      className={`inline-flex items-center gap-1.5 rounded-md px-2.5 py-1 transition-colors ${
                        displayMode === 'instrument'
                          ? 'bg-[#66BB6A]/20 text-[#66BB6A]'
                          : 'text-zinc-400 hover:text-white'
                      }`}
                    >
                      <Music2 className="h-3.5 w-3.5" />
                      <span>{t.device.instrumentMode}</span>
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        setManualOverride(
                          manualOverride === 'scientific' ? null : 'scientific'
                        )
                      }
                      className={`inline-flex items-center gap-1.5 rounded-md px-2.5 py-1 transition-colors ${
                        displayMode === 'scientific'
                          ? 'bg-[#1976D2]/30 text-[#64B5F6]'
                          : 'text-zinc-400 hover:text-white'
                      }`}
                    >
                      <Activity className="h-3.5 w-3.5" />
                      <span>{t.device.scientificMode}</span>
                    </button>
                  </div>
                </div>

                {/* Morphing Viewport */}
                <AnimatePresence mode="wait">
                  {displayMode === 'instrument' ? (
                    <motion.div
                      key="mode-instrument"
                      initial={{ opacity: 0, y: 8 }}
                      animate={{ opacity: 1, y: 0 }}
                      exit={{ opacity: 0, y: -8 }}
                      transition={{ duration: 0.25 }}
                    >
                      <InstrumentSimulatorView
                        t={t.device}
                        isInView={isInView}
                        reducedMotion={reducedMotion}
                      />
                    </motion.div>
                  ) : (
                    <motion.div
                      key="mode-scientific"
                      initial={{ opacity: 0, y: 8 }}
                      animate={{ opacity: 1, y: 0 }}
                      exit={{ opacity: 0, y: -8 }}
                      transition={{ duration: 0.25 }}
                    >
                      <ScientificSimulatorView
                        t={t.device}
                        isInView={isInView}
                        reducedMotion={reducedMotion}
                      />
                    </motion.div>
                  )}
                </AnimatePresence>
              </motion.div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function InstrumentSimulatorView({
  t,
  isInView,
  reducedMotion,
}: {
  t: Translations['showcase']['device'];
  isInView: boolean;
  reducedMotion: boolean;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const strings = [
    { note: 'E2', hz: '82.41' },
    { note: 'A2', hz: '110.00', active: true },
    { note: 'D3', hz: '146.83' },
    { note: 'G3', hz: '196.00' },
    { note: 'B3', hz: '246.94' },
    { note: 'E4', hz: '329.63' },
  ];

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let tPhase = 0;

    const resize = () => {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      canvas.width = canvas.clientWidth * dpr;
      canvas.height = canvas.clientHeight * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };
    resize();

    const draw = () => {
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      ctx.clearRect(0, 0, w, h);

      const midY = h * 0.5;
      const bandPx = 20; // +-5 cents band

      // Tolerance band
      ctx.fillStyle = 'rgba(102, 187, 106, 0.08)';
      ctx.fillRect(0, midY - bandPx, w, bandPx * 2);

      // Dashed tolerance limits
      ctx.save();
      ctx.setLineDash([4, 4]);
      ctx.strokeStyle = 'rgba(102, 187, 106, 0.4)';
      ctx.beginPath();
      ctx.moveTo(0, midY - bandPx);
      ctx.lineTo(w, midY - bandPx);
      ctx.moveTo(0, midY + bandPx);
      ctx.lineTo(w, midY + bandPx);
      ctx.stroke();
      ctx.restore();

      // Zero line
      ctx.strokeStyle = 'rgba(255, 255, 255, 0.14)';
      ctx.beginPath();
      ctx.moveTo(0, midY);
      ctx.lineTo(w, midY);
      ctx.stroke();

      // Pitch history curve
      ctx.beginPath();
      ctx.strokeStyle = '#66BB6A';
      ctx.lineWidth = 2.2;
      for (let x = 0; x <= w; x += 3) {
        const nx = x / w;
        const env = Math.exp(-nx * 1.4);
        const offset =
          Math.sin(nx * 14 - tPhase) * 14 * env +
          Math.cos(nx * 6 - tPhase * 0.6) * 5;
        const y = midY + offset;
        if (x === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // Current head dot
      const headY = midY + Math.sin(14 - tPhase) * 14 * Math.exp(-1.4) + Math.cos(6 - tPhase * 0.6) * 5;
      ctx.fillStyle = '#66BB6A';
      ctx.beginPath();
      ctx.arc(w - 6, headY, 4.5, 0, Math.PI * 2);
      ctx.fill();

      if (!reducedMotion && isInView) {
        tPhase += 0.05;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();
    return () => cancelAnimationFrame(rafId);
  }, [isInView, reducedMotion]);

  return (
    <div className="space-y-4">
      {/* Auto Target Header */}
      <div className="flex items-center justify-between rounded-xl border border-[#66BB6A]/25 bg-[#66BB6A]/10 px-4 py-3">
        <div>
          <div className="font-mono text-[11px] text-[#66BB6A]">{t.autoTarget}</div>
          <div className="mt-0.5 font-mono text-2xl font-bold text-white tabular-nums">
            A2 · 110.00 Hz
          </div>
        </div>
        <div className="text-right font-mono tabular-nums">
          <div className="text-xl font-bold text-[#66BB6A]">0.0¢</div>
          <div className="text-[11px] text-zinc-400">±5¢ TOLERANCE</div>
        </div>
      </div>

      {/* Note Staff SVG */}
      <div className="rounded-xl border border-white/10 bg-[#07080A] p-4">
        <div className="mb-2 flex justify-between font-mono text-[10px] text-zinc-500">
          <span>NOTE STAFF (GONVILLE)</span>
          <span>BASS CLEF</span>
        </div>
        <svg viewBox="0 0 400 76" className="h-20 w-full">
          {[18, 28, 38, 48, 58].map((y) => (
            <line
              key={y}
              x1="12"
              y1={y}
              x2="388"
              y2={y}
              stroke="rgba(255,255,255,0.18)"
              strokeWidth="1"
            />
          ))}
          {/* Bass clef stylized indicator */}
          <text x="24" y="45" className="fill-zinc-400 font-serif text-3xl">
            𝄢
          </text>
          {/* Target Note A2 on bottom line */}
          <ellipse cx="210" cy="58" rx="8" ry="5.5" fill="#66BB6A" transform="rotate(-15 210 58)" />
          <line x1="217" y1="56" x2="217" y2="24" stroke="#66BB6A" strokeWidth="2" />
          <text x="232" y="62" className="fill-[#66BB6A] font-mono text-xs">
            A2 (110.0 Hz)
          </text>
        </svg>
      </div>

      {/* Pitch History Canvas */}
      <div className="rounded-xl border border-white/10 bg-[#07080A] p-4">
        <div className="mb-2 flex items-center justify-between font-mono text-[10px] text-zinc-400">
          <span>{t.pitchHistory}</span>
          <span className="text-[#66BB6A]">60 FPS TRACE</span>
        </div>
        <canvas ref={canvasRef} className="h-28 w-full" />
      </div>

      {/* String Selector Pills */}
      <div className="grid grid-cols-6 gap-2">
        {strings.map((s) => (
          <div
            key={s.note}
            className={`rounded-lg border py-2 text-center font-mono transition-colors ${
              s.active
                ? 'border-[#66BB6A] bg-[#66BB6A]/15 text-white'
                : 'border-white/10 bg-[#0A0C10] text-zinc-500'
            }`}
          >
            <div className="text-xs font-bold">{s.note}</div>
            <div className="text-[10px] tabular-nums">{s.hz}</div>
          </div>
        ))}
      </div>
    </div>
  );
}

function ScientificSimulatorView({
  t,
  isInView,
  reducedMotion,
}: {
  t: Translations['showcase']['device'];
  isInView: boolean;
  reducedMotion: boolean;
}) {
  const oscRef = useRef<HTMLCanvasElement | null>(null);
  const fftRef = useRef<HTMLCanvasElement | null>(null);
  const acfRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    let rafId = 0;
    let phase = 0;

    const setupCanvas = (canvas: HTMLCanvasElement | null) => {
      if (!canvas) return null;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      canvas.width = canvas.clientWidth * dpr;
      canvas.height = canvas.clientHeight * dpr;
      const ctx = canvas.getContext('2d');
      if (ctx) ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      return ctx;
    };

    const oscCtx = setupCanvas(oscRef.current);
    const fftCtx = setupCanvas(fftRef.current);
    const acfCtx = setupCanvas(acfRef.current);

    const draw = () => {
      // 1. Oscilloscope
      if (oscCtx && oscRef.current) {
        const w = oscRef.current.clientWidth;
        const h = oscRef.current.clientHeight;
        oscCtx.clearRect(0, 0, w, h);
        oscCtx.strokeStyle = '#64B5F6';
        oscCtx.lineWidth = 1.8;
        oscCtx.beginPath();
        for (let x = 0; x <= w; x += 2) {
          const nx = (x / w) * Math.PI * 6;
          const y =
            h * 0.5 +
            (Math.sin(nx + phase) * 0.55 +
              Math.sin(nx * 2 + phase * 1.4) * 0.3 +
              Math.sin(nx * 3 + phase * 2) * 0.15) *
              (h * 0.38);
          if (x === 0) oscCtx.moveTo(x, y);
          else oscCtx.lineTo(x, y);
        }
        oscCtx.stroke();
      }

      // 2. FFT Power Spectrum
      if (fftCtx && fftRef.current) {
        const w = fftRef.current.clientWidth;
        const h = fftRef.current.clientHeight;
        fftCtx.clearRect(0, 0, w, h);
        const peaks = [0.14, 0.28, 0.42, 0.56, 0.72];
        const heights = [0.88, 0.62, 0.38, 0.22, 0.12];

        fftCtx.beginPath();
        fftCtx.strokeStyle = '#66BB6A';
        fftCtx.lineWidth = 1.8;
        for (let x = 0; x <= w; x += 2) {
          const nx = x / w;
          let mag = 0.04 + Math.sin(nx * 40 + phase) * 0.015;
          peaks.forEach((p, idx) => {
            const dist = (nx - p) / 0.018;
            mag += heights[idx] * Math.exp(-dist * dist);
          });
          const y = h - Math.min(0.95, mag) * (h * 0.88);
          if (x === 0) fftCtx.moveTo(x, y);
          else fftCtx.lineTo(x, y);
        }
        fftCtx.stroke();

        // Harmonic markers
        peaks.slice(0, 3).forEach((p, idx) => {
          const px = p * w;
          const py = h - heights[idx] * (h * 0.88);
          fftCtx.fillStyle = '#66BB6A';
          fftCtx.beginPath();
          fftCtx.arc(px, py, 3, 0, Math.PI * 2);
          fftCtx.fill();
        });
      }

      // 3. Autocorrelation
      if (acfCtx && acfRef.current) {
        const w = acfRef.current.clientWidth;
        const h = acfRef.current.clientHeight;
        acfCtx.clearRect(0, 0, w, h);
        acfCtx.beginPath();
        acfCtx.strokeStyle = '#FFB74D';
        acfCtx.lineWidth = 1.8;
        for (let x = 0; x <= w; x += 2) {
          const nx = x / w;
          const decay = Math.exp(-nx * 1.1);
          const val = Math.cos(nx * Math.PI * 6 + Math.sin(phase) * 0.05) * decay;
          const y = h * 0.52 - val * (h * 0.38);
          if (x === 0) acfCtx.moveTo(x, y);
          else acfCtx.lineTo(x, y);
        }
        acfCtx.stroke();
      }

      if (!reducedMotion && isInView) {
        phase += 0.06;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();
    return () => cancelAnimationFrame(rafId);
  }, [isInView, reducedMotion]);

  return (
    <div className="space-y-3">
      <div className="rounded-xl border border-white/10 bg-[#07080A] p-3.5">
        <div className="mb-1.5 flex items-center justify-between font-mono text-[10px] text-zinc-400">
          <span>1. {t.oscilloscope}</span>
          <span className="text-[#64B5F6]">HANN WINDOW · 4096 SAMPLES</span>
        </div>
        <canvas ref={oscRef} className="h-20 w-full" />
      </div>

      <div className="rounded-xl border border-white/10 bg-[#07080A] p-3.5">
        <div className="mb-1.5 flex items-center justify-between font-mono text-[10px] text-zinc-400">
          <span>2. {t.spectrum}</span>
          <span className="text-[#66BB6A]">PEAKS: f₀=110Hz · 2f₀ · 3f₀</span>
        </div>
        <canvas ref={fftRef} className="h-24 w-full" />
      </div>

      <div className="rounded-xl border border-white/10 bg-[#07080A] p-3.5">
        <div className="mb-1.5 flex items-center justify-between font-mono text-[10px] text-zinc-400">
          <span>3. {t.autocorrelation}</span>
          <span className="text-[#FFB74D]">NSDF τ₁ = 9.09 ms</span>
        </div>
        <canvas ref={acfRef} className="h-20 w-full" />
      </div>
    </div>
  );
}
