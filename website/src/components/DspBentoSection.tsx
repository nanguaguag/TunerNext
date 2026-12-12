import { useEffect, useRef, useState, type ReactNode } from 'react';
import { motion } from 'framer-motion';
import { Cpu, GitBranch, Sliders, Waves } from 'lucide-react';
import { useInViewPause, useReducedMotion } from '../hooks/useInViewPause';
import type { Translations } from '../i18n/translations';

interface DspBentoSectionProps {
  t: Translations['dsp'];
}

function SpotlightCard({
  children,
  className = '',
  delay = 0,
}: {
  children: ReactNode;
  className?: string;
  delay?: number;
}) {
  const [pos, setPos] = useState({ x: -300, y: -300 });

  const handleMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    const rect = e.currentTarget.getBoundingClientRect();
    setPos({ x: e.clientX - rect.left, y: e.clientY - rect.top });
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, amount: 0.2 }}
      transition={{ duration: 0.5, delay }}
      onMouseMove={handleMouseMove}
      onMouseLeave={() => setPos({ x: -300, y: -300 })}
      className={`group relative overflow-hidden rounded-2xl border border-white/10 bg-[#0C0E13] p-6 transition-colors hover:border-white/20 ${className}`}
    >
      <div
        aria-hidden="true"
        className="pointer-events-none absolute -inset-px opacity-0 transition-opacity duration-300 group-hover:opacity-100"
        style={{
          background: `radial-gradient(380px circle at ${pos.x}px ${pos.y}px, rgba(102, 187, 106, 0.13), transparent 60%)`,
        }}
      />
      <div className="relative z-10 flex h-full flex-col justify-between">{children}</div>
    </motion.div>
  );
}

export function DspBentoSection({ t }: DspBentoSectionProps) {
  const { ref: sectionRef, isInView } = useInViewPause<HTMLElement>('120px');
  const reducedMotion = useReducedMotion();

  const [selectedAlgo, setSelectedAlgo] = useState<'pyin' | 'mpm' | 'twm'>('pyin');
  const [stiffnessB, setStiffnessB] = useState<number>(0.00035);

  return (
    <section
      id="dsp"
      ref={sectionRef}
      className="relative border-t border-white/10 bg-[#07080A] py-24 acoustic-grid-fine"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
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

        {/* Asymmetric Bento Grid */}
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-12">
          {/* Card 1: Multi-Algorithm Pitch Matrix (Wide) */}
          <SpotlightCard className="lg:col-span-7" delay={0}>
            <div>
              <div className="mb-4 flex items-center justify-between">
                <div className="inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#66BB6A]">
                  <Cpu className="h-3.5 w-3.5" />
                  <span>{t.multiEngine.subtitle}</span>
                </div>
              </div>

              <h3 className="text-xl font-bold text-white sm:text-2xl">
                {t.multiEngine.title}
              </h3>
              <p className="mt-2 text-sm text-zinc-400">{t.multiEngine.desc}</p>

              {/* Algo Selector */}
              <div className="mt-5 grid grid-cols-3 gap-2">
                {(['pyin', 'mpm', 'twm'] as const).map((key) => {
                  const algo = t.multiEngine.algos[key];
                  const active = selectedAlgo === key;
                  return (
                    <button
                      key={key}
                      type="button"
                      onClick={() => setSelectedAlgo(key)}
                      className={`rounded-xl border p-3 text-left transition-all ${
                        active
                          ? 'border-[#66BB6A]/60 bg-[#66BB6A]/10 text-white'
                          : 'border-white/10 bg-[#080A0E] text-zinc-400 hover:border-white/20 hover:text-zinc-200'
                      }`}
                    >
                      <div className="font-mono text-xs font-bold uppercase">
                        {key}
                      </div>
                      <div className="mt-1 truncate text-[11px] opacity-80">
                        {algo.tag}
                      </div>
                    </button>
                  );
                })}
              </div>

              {/* Active Algo Visualization */}
              <div className="mt-4 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="mb-2 flex items-center justify-between">
                  <span className="text-xs font-semibold text-white">
                    {t.multiEngine.algos[selectedAlgo].name}
                  </span>
                  <span className="font-mono text-[10px] text-[#66BB6A]">
                    {t.multiEngine.algos[selectedAlgo].tag}
                  </span>
                </div>
                <AlgoCanvas
                  algo={selectedAlgo}
                  isInView={isInView}
                  reducedMotion={reducedMotion}
                />
                <p className="mt-2.5 text-xs leading-relaxed text-zinc-400">
                  {t.multiEngine.algos[selectedAlgo].desc}
                </p>
              </div>
            </div>
          </SpotlightCard>

          {/* Card 2: Inharmonicity Compensation */}
          <SpotlightCard className="lg:col-span-5" delay={0.08}>
            <div>
              <div className="mb-4 inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#FFB74D]">
                <Sliders className="h-3.5 w-3.5" />
                <span>fₙ = n·f₀·√(1 + B·n²)</span>
              </div>
              <h3 className="text-xl font-bold text-white">
                {t.inharmonicity.title}
              </h3>
              <p className="mt-2 text-sm text-zinc-400">{t.inharmonicity.desc}</p>

              {/* Interactive Stiffness B Slider */}
              <div className="mt-5 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="mb-2 flex items-center justify-between font-mono text-xs">
                  <span className="text-zinc-400">{t.inharmonicity.stiffnessLabel}</span>
                  <span className="text-[#FFB74D] tabular-nums">
                    B = {stiffnessB.toFixed(5)}
                  </span>
                </div>
                <input
                  type="range"
                  min={0}
                  max={0.0006}
                  step={0.00005}
                  value={stiffnessB}
                  onChange={(e) => setStiffnessB(parseFloat(e.target.value))}
                  className="w-full accent-[#FFB74D]"
                />

                {/* Harmonic Partial Shift Bars */}
                <div className="mt-4 space-y-2.5">
                  {[1, 2, 3, 4, 5, 6].map((n) => {
                    const idealPct = (n / 6.5) * 100;
                    const stretchFactor = Math.sqrt(1 + stiffnessB * n * n * 18);
                    const stretchedPct = Math.min(98, idealPct * stretchFactor);
                    const centsShift = 1200 * Math.log2(Math.sqrt(1 + stiffnessB * n * n));

                    return (
                      <div key={n} className="space-y-1 font-mono text-[10px]">
                        <div className="flex justify-between text-zinc-400">
                          <span>n={n}</span>
                          <span className="text-[#FFB74D] tabular-nums">
                            +{centsShift.toFixed(1)}¢
                          </span>
                        </div>
                        <div className="relative h-2 rounded-full bg-white/5">
                          <div
                            className="absolute top-0 bottom-0 w-0.5 bg-white/40"
                            style={{ left: `${idealPct}%` }}
                            title={t.inharmonicity.ideal}
                          />
                          <div
                            className="h-full rounded-full bg-[#FFB74D]/80 transition-all duration-150"
                            style={{ width: `${stretchedPct}%` }}
                          />
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            </div>
          </SpotlightCard>

          {/* Card 3: Zero-Jank Isolate Pipeline */}
          <SpotlightCard className="lg:col-span-5" delay={0.14}>
            <div>
              <div className="mb-4 inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#64B5F6]">
                <GitBranch className="h-3.5 w-3.5" />
                <span>DART ISOLATE CONCURRENCY</span>
              </div>
              <h3 className="text-xl font-bold text-white">{t.pipeline.title}</h3>
              <p className="mt-2 text-sm text-zinc-400">{t.pipeline.desc}</p>

              {/* Animated Pipeline Diagram */}
              <div className="mt-6 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="flex items-center justify-between gap-2">
                  {t.pipeline.nodes.map((node, i) => (
                    <div key={node} className="flex flex-1 items-center">
                      <div className="w-full rounded-lg border border-white/15 bg-[#11151C] px-2 py-3 text-center font-mono text-[11px] font-medium text-zinc-200">
                        {node}
                      </div>
                      {i < 2 && (
                        <div className="relative mx-1.5 h-0.5 w-8 shrink-0 overflow-hidden bg-white/15">
                          {!reducedMotion && (
                            <motion.div
                              className="absolute inset-y-0 w-3 bg-[#64B5F6]"
                              animate={{ x: [-12, 32] }}
                              transition={{
                                repeat: Infinity,
                                duration: 1.1,
                                delay: i * 0.35,
                                ease: 'linear',
                              }}
                            />
                          )}
                        </div>
                      )}
                    </div>
                  ))}
                </div>
                <div className="mt-3 text-center font-mono text-[11px] text-[#64B5F6]">
                  {t.pipeline.latency}
                </div>
              </div>
            </div>
          </SpotlightCard>

          {/* Card 4: Signal Quality & Adaptive Smoothing */}
          <SpotlightCard className="lg:col-span-7" delay={0.2}>
            <div>
              <div className="mb-4 inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#66BB6A]">
                <Waves className="h-3.5 w-3.5" />
                <span>ACOUSTIC WEIGHTING + CENTS PITCH SMOOTHER</span>
              </div>
              <h3 className="text-xl font-bold text-white">{t.filtering.title}</h3>
              <p className="mt-2 text-sm text-zinc-400">{t.filtering.desc}</p>

              <div className="mt-5 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="mb-2 flex items-center gap-4 font-mono text-[11px]">
                  <span className="inline-flex items-center gap-1.5 text-[#EF5350]">
                    <span className="h-2 w-2 rounded-full bg-[#EF5350]" />
                    {t.filtering.rawLabel}
                  </span>
                  <span className="inline-flex items-center gap-1.5 text-[#66BB6A]">
                    <span className="h-2 w-2 rounded-full bg-[#66BB6A]" />
                    {t.filtering.smoothedLabel}
                  </span>
                </div>
                <SmoothingCanvas isInView={isInView} reducedMotion={reducedMotion} />
              </div>
            </div>
          </SpotlightCard>
        </div>
      </div>
    </section>
  );
}

function AlgoCanvas({
  algo,
  isInView,
  reducedMotion,
}: {
  algo: 'pyin' | 'mpm' | 'twm';
  isInView: boolean;
  reducedMotion: boolean;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let t = 0;

    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = canvas.clientWidth * dpr;
    canvas.height = canvas.clientHeight * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

    const draw = () => {
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      ctx.clearRect(0, 0, w, h);

      if (algo === 'pyin') {
        // Multi-candidate probability dots + Viterbi path
        for (let i = 0; i < 18; i++) {
          const x = (i / 17) * (w - 24) + 12;
          const mainY = h * 0.52 + Math.sin(i * 0.4 + t) * 10;
          // Secondary ghost candidates
          ctx.fillStyle = 'rgba(255,255,255,0.16)';
          ctx.beginPath();
          ctx.arc(x, mainY - 22, 2.5, 0, Math.PI * 2);
          ctx.arc(x, mainY + 20, 2, 0, Math.PI * 2);
          ctx.fill();
        }
        ctx.beginPath();
        ctx.strokeStyle = '#66BB6A';
        ctx.lineWidth = 2.2;
        for (let i = 0; i < 18; i++) {
          const x = (i / 17) * (w - 24) + 12;
          const y = h * 0.52 + Math.sin(i * 0.4 + t) * 10;
          if (i === 0) ctx.moveTo(x, y);
          else ctx.lineTo(x, y);
        }
        ctx.stroke();
      } else if (algo === 'mpm') {
        // NSDF curve with first major peak locked
        ctx.beginPath();
        ctx.strokeStyle = '#64B5F6';
        ctx.lineWidth = 2;
        for (let x = 0; x <= w; x += 2) {
          const nx = (x / w) * Math.PI * 4.5;
          const val = Math.cos(nx - t * 0.3) * Math.exp(-(x / w) * 0.5);
          const y = h * 0.55 - val * (h * 0.36);
          if (x === 0) ctx.moveTo(x, y);
          else ctx.lineTo(x, y);
        }
        ctx.stroke();

        // First peak marker
        const peakX = w * 0.44;
        const peakY = h * 0.24;
        ctx.fillStyle = '#66BB6A';
        ctx.beginPath();
        ctx.arc(peakX, peakY, 4.5, 0, Math.PI * 2);
        ctx.fill();
      } else {
        // TWM harmonic comb bars
        const count = 8;
        for (let i = 1; i <= count; i++) {
          const bx = (i / (count + 1)) * w;
          const bh = (h * 0.72) / Math.pow(i, 0.75) + Math.sin(t + i) * 3;
          ctx.fillStyle = i <= 4 ? 'rgba(102,187,106,0.75)' : 'rgba(255,183,77,0.55)';
          ctx.fillRect(bx - 5, h - bh - 6, 10, bh);
        }
      }

      if (!reducedMotion && isInView) {
        t += 0.04;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();
    return () => cancelAnimationFrame(rafId);
  }, [algo, isInView, reducedMotion]);

  return <canvas ref={canvasRef} className="h-24 w-full" />;
}

function SmoothingCanvas({
  isInView,
  reducedMotion,
}: {
  isInView: boolean;
  reducedMotion: boolean;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let phase = 0;

    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = canvas.clientWidth * dpr;
    canvas.height = canvas.clientHeight * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

    const draw = () => {
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      ctx.clearRect(0, 0, w, h);

      const mid = h * 0.5;

      // Raw jittery line
      ctx.beginPath();
      ctx.strokeStyle = 'rgba(239, 83, 80, 0.55)';
      ctx.lineWidth = 1.4;
      for (let x = 0; x <= w; x += 4) {
        const nx = x / w;
        const jitter =
          Math.sin(nx * 45 - phase * 2) * 14 +
          Math.cos(nx * 90 - phase * 3) * 9;
        const y = mid + jitter;
        if (x === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();

      // Smoothed green line
      ctx.beginPath();
      ctx.strokeStyle = '#66BB6A';
      ctx.lineWidth = 2.4;
      for (let x = 0; x <= w; x += 4) {
        const nx = x / w;
        const smooth = Math.sin(nx * 6 - phase * 0.5) * 3.5;
        const y = mid + smooth;
        if (x === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();

      if (!reducedMotion && isInView) {
        phase += 0.05;
        rafId = requestAnimationFrame(draw);
      }
    };

    draw();
    return () => cancelAnimationFrame(rafId);
  }, [isInView, reducedMotion]);

  return <canvas ref={canvasRef} className="h-28 w-full" />;
}
