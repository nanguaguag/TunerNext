import { useState } from 'react';
import { motion } from 'framer-motion';
import { Compass, FileCode2, TrendingUp } from 'lucide-react';
import type { Translations } from '../i18n/translations';

interface TemperamentStretchSectionProps {
  t: Translations['temperaments'];
}

interface TemperamentPreset {
  id: string;
  label: string;
  sub: string;
  // Cents deviation from 12-TET in Circle of Fifths order:
  // C, G, D, A, E, B, F#, C#, G#, D#, A#, F
  deviations: number[];
}

const CIRCLE_NOTES = ['C', 'G', 'D', 'A', 'E', 'B', 'F♯', 'C♯', 'G♯', 'D♯', 'A♯', 'F'];

const TEMPERAMENT_PRESETS: TemperamentPreset[] = [
  {
    id: '12tet',
    label: '12-TET',
    sub: 'Equal Temperament',
    deviations: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  },
  {
    id: 'pure',
    label: 'Just Intonation',
    sub: 'Rational (5-Limit)',
    deviations: [0, +2.0, +3.9, -15.6, -13.7, -11.8, -9.8, +11.7, +13.7, +15.6, +17.6, -2.0],
  },
  {
    id: 'meantone',
    label: '1/4-Comma Meantone',
    sub: 'Chain of Fifths',
    deviations: [0, -3.4, -6.8, -10.3, -13.7, -17.1, -20.5, -24.0, -27.4, +10.3, +6.8, +3.4],
  },
  {
    id: 'werckmeister',
    label: 'Werckmeister III',
    sub: 'Well-Tempered',
    deviations: [0, -3.9, -7.8, -11.7, -9.8, -9.8, -9.8, -9.8, -7.8, -5.9, -3.9, +2.0],
  },
  {
    id: 'edo19',
    label: '19-EDO · Scala',
    sub: '.scl / .kbm Microtonal',
    deviations: [0, -7.2, -14.5, -21.7, -28.9, +26.3, +19.1, +11.8, +4.6, -2.6, -9.9, +7.2],
  },
];

// Railsback S-curve sample points (A0 = 0 .. C8 = 1)
const RAILSBACK_POINTS = [
  { key: 'A0', norm: 0.0, cents: -28.4 },
  { key: 'A1', norm: 0.14, cents: -16.2 },
  { key: 'A2', norm: 0.28, cents: -7.5 },
  { key: 'A3', norm: 0.42, cents: -2.1 },
  { key: 'A4', norm: 0.56, cents: 0.0 },
  { key: 'A5', norm: 0.70, cents: +5.4 },
  { key: 'A6', norm: 0.84, cents: +16.8 },
  { key: 'C8', norm: 1.0, cents: +33.6 },
];

export function TemperamentStretchSection({ t }: TemperamentStretchSectionProps) {
  const [selectedId, setSelectedId] = useState<string>('meantone');
  const [hoverIdx, setHoverIdx] = useState<number>(4); // Default A4

  const activePreset =
    TEMPERAMENT_PRESETS.find((p) => p.id === selectedId) ?? TEMPERAMENT_PRESETS[0];

  const hoveredPoint = RAILSBACK_POINTS[hoverIdx];

  return (
    <section
      id="temperaments"
      className="relative border-t border-white/10 bg-[#080A0E] py-24"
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

        <div className="grid grid-cols-1 gap-8 lg:grid-cols-12">
          {/* Left: Circle of Fifths + Scala */}
          <div className="rounded-2xl border border-white/10 bg-[#0C0E13] p-6 lg:col-span-6">
            <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
              <span className="inline-flex items-center gap-2 font-mono text-xs text-[#66BB6A]">
                <Compass className="h-4 w-4" />
                <span>{t.circle.rootLabel}</span>
              </span>
              <span className="inline-flex items-center gap-1.5 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 font-mono text-[11px] text-zinc-300">
                <FileCode2 className="h-3.5 w-3.5 text-[#64B5F6]" />
                {t.circle.scalaBadge}
              </span>
            </div>

            <h3 className="text-xl font-bold text-white">{t.circle.title}</h3>
            <p className="mt-2 text-sm text-zinc-400">{t.circle.desc}</p>

            {/* Interactive Circle of Fifths SVG */}
            <div className="my-6 flex justify-center">
              <svg viewBox="0 0 340 340" className="h-72 w-72 sm:h-80 sm:w-80">
                {/* Outer reference ring */}
                <circle
                  cx="170"
                  cy="170"
                  r="122"
                  fill="none"
                  stroke="rgba(255,255,255,0.1)"
                  strokeDasharray="4 4"
                />
                <circle
                  cx="170"
                  cy="170"
                  r="78"
                  fill="none"
                  stroke="rgba(255,255,255,0.06)"
                />

                {/* Deformed Polygon based on cents deviation */}
                <motion.polygon
                  fill="rgba(102, 187, 106, 0.1)"
                  stroke="#66BB6A"
                  strokeWidth="1.8"
                  animate={{
                    points: CIRCLE_NOTES.map((_, i) => {
                      const angle = ((i * 30 - 90) * Math.PI) / 180;
                      const dev = activePreset.deviations[i];
                      const r = 112 + dev * 0.9;
                      const x = 170 + r * Math.cos(angle);
                      const y = 170 + r * Math.sin(angle);
                      return `${x.toFixed(1)},${y.toFixed(1)}`;
                    }).join(' '),
                  }}
                  transition={{ type: 'spring', stiffness: 120, damping: 18 }}
                />

                {/* 12 Pitch Nodes */}
                {CIRCLE_NOTES.map((note, i) => {
                  const angle = ((i * 30 - 90) * Math.PI) / 180;
                  const dev = activePreset.deviations[i];
                  const rNode = 122;
                  const x = 170 + rNode * Math.cos(angle);
                  const y = 170 + rNode * Math.sin(angle);

                  const isZero = Math.abs(dev) < 0.5;
                  const isFlat = dev < -0.5;

                  return (
                    <g key={note}>
                      <line
                        x1="170"
                        y1="170"
                        x2={x}
                        y2={y}
                        stroke="rgba(255,255,255,0.05)"
                      />
                      <circle
                        cx={x}
                        cy={y}
                        r="16"
                        fill="#0D1015"
                        stroke={
                          isZero ? '#66BB6A' : isFlat ? '#64B5F6' : '#EF5350'
                        }
                        strokeWidth="1.5"
                      />
                      <text
                        x={x}
                        y={y - 2}
                        textAnchor="middle"
                        dominantBaseline="middle"
                        className="fill-white font-mono text-[10px] font-bold"
                      >
                        {note}
                      </text>
                      <text
                        x={x}
                        y={y + 8}
                        textAnchor="middle"
                        dominantBaseline="middle"
                        className={`font-mono text-[8px] tabular-nums ${
                          isZero
                            ? 'fill-[#66BB6A]'
                            : isFlat
                            ? 'fill-[#64B5F6]'
                            : 'fill-[#EF5350]'
                        }`}
                      >
                        {dev > 0 ? `+${dev.toFixed(0)}` : dev.toFixed(0)}¢
                      </text>
                    </g>
                  );
                })}

                {/* Center Label */}
                <text
                  x="170"
                  y="165"
                  textAnchor="middle"
                  className="fill-white font-sans text-xs font-semibold"
                >
                  {activePreset.label}
                </text>
                <text
                  x="170"
                  y="181"
                  textAnchor="middle"
                  className="fill-zinc-400 font-mono text-[10px]"
                >
                  {activePreset.sub}
                </text>
              </svg>
            </div>

            {/* Temperament Switcher Buttons */}
            <div className="flex flex-wrap gap-2">
              {TEMPERAMENT_PRESETS.map((preset) => {
                const active = preset.id === selectedId;
                return (
                  <button
                    key={preset.id}
                    type="button"
                    onClick={() => setSelectedId(preset.id)}
                    className={`rounded-lg border px-3 py-1.5 font-mono text-xs transition-all ${
                      active
                        ? 'border-[#66BB6A] bg-[#66BB6A]/15 text-[#66BB6A]'
                        : 'border-white/10 bg-[#080A0E] text-zinc-400 hover:border-white/25 hover:text-white'
                    }`}
                  >
                    {preset.label}
                  </button>
                );
              })}
            </div>
          </div>

          {/* Right: Railsback Stretch Tuning Curve */}
          <div className="flex flex-col justify-between rounded-2xl border border-white/10 bg-[#0C0E13] p-6 lg:col-span-6">
            <div>
              <div className="mb-4 inline-flex items-center gap-2 font-mono text-xs text-[#FFB74D]">
                <TrendingUp className="h-4 w-4" />
                <span>RAILSBACK CURVE · PIANO STRETCH</span>
              </div>
              <h3 className="text-xl font-bold text-white">{t.stretch.title}</h3>
              <p className="mt-2 text-sm text-zinc-400">{t.stretch.desc}</p>
            </div>

            {/* Interactive SVG S-Curve */}
            <div className="my-6 rounded-xl border border-white/10 bg-[#07080A] p-4">
              <div className="mb-3 flex items-center justify-between font-mono text-xs">
                <span className="text-zinc-400">{t.stretch.hoverHint}</span>
                <span className="rounded bg-[#FFB74D]/15 px-2.5 py-1 text-[#FFB74D] tabular-nums">
                  {hoveredPoint.key}:{' '}
                  {hoveredPoint.cents > 0
                    ? `+${hoveredPoint.cents.toFixed(1)}`
                    : hoveredPoint.cents.toFixed(1)}
                  ¢
                </span>
              </div>

              <svg viewBox="0 0 460 220" className="h-56 w-full overflow-visible">
                {/* Zero reference line */}
                <line
                  x1="30"
                  y1="115"
                  x2="430"
                  y2="115"
                  stroke="rgba(255,255,255,0.16)"
                  strokeDasharray="4 4"
                />
                <text x="8" y="118" className="fill-zinc-500 font-mono text-[10px]">
                  0¢
                </text>
                <text x="4" y="34" className="fill-zinc-500 font-mono text-[10px]">
                  +35¢
                </text>
                <text x="4" y="196" className="fill-zinc-500 font-mono text-[10px]">
                  -30¢
                </text>

                {/* Scroll-animated S-curve */}
                <motion.path
                  d="M 40 185 C 120 155, 190 120, 260 115 C 330 110, 385 65, 425 28"
                  fill="none"
                  stroke="#FFB74D"
                  strokeWidth="3"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  whileInView={{ pathLength: 1 }}
                  viewport={{ once: true, amount: 0.4 }}
                  transition={{ duration: 1.4, ease: 'easeInOut' }}
                />

                {/* Interactive Hover Nodes */}
                {RAILSBACK_POINTS.map((pt, idx) => {
                  const cx = 40 + pt.norm * 385;
                  const cy = 115 - pt.cents * 2.5;
                  const isActive = idx === hoverIdx;

                  return (
                    <g
                      key={pt.key}
                      className="cursor-pointer"
                      onMouseEnter={() => setHoverIdx(idx)}
                      onClick={() => setHoverIdx(idx)}
                    >
                      <circle cx={cx} cy={cy} r="14" fill="transparent" />
                      <circle
                        cx={cx}
                        cy={cy}
                        r={isActive ? 6 : 3.5}
                        fill={isActive ? '#FFB74D' : '#181A20'}
                        stroke="#FFB74D"
                        strokeWidth="2"
                      />
                      <text
                        x={cx}
                        y="212"
                        textAnchor="middle"
                        className={`font-mono text-[10px] ${
                          isActive ? 'fill-[#FFB74D] font-bold' : 'fill-zinc-500'
                        }`}
                      >
                        {pt.key}
                      </text>
                    </g>
                  );
                })}
              </svg>
            </div>

            {/* Register Summary */}
            <div className="grid grid-cols-3 gap-2 text-center font-mono text-xs">
              <div className="rounded-lg border border-white/10 bg-[#080A0E] p-2.5">
                <div className="text-zinc-400">{t.stretch.bass}</div>
                <div className="mt-1 font-bold text-[#64B5F6]">-28.4¢</div>
              </div>
              <div className="rounded-lg border border-white/10 bg-[#080A0E] p-2.5">
                <div className="text-zinc-400">{t.stretch.mid}</div>
                <div className="mt-1 font-bold text-[#66BB6A]">0.0¢</div>
              </div>
              <div className="rounded-lg border border-white/10 bg-[#080A0E] p-2.5">
                <div className="text-zinc-400">{t.stretch.treble}</div>
                <div className="mt-1 font-bold text-[#FFB74D]">+33.6¢</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
