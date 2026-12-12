import { useState } from 'react';
import { motion } from 'framer-motion';
import { Download, FileAudio, FolderInput, Globe2, Plus, RefreshCw } from 'lucide-react';
import type { Translations } from '../i18n/translations';

interface WorkflowMarqueeSectionProps {
  t: Translations['workflow'];
}

const LANGUAGES = [
  { code: 'ZH', name: '简体中文' },
  { code: 'EN', name: 'English' },
  { code: 'JA', name: '日本語' },
  { code: 'DE', name: 'Deutsch' },
  { code: 'FR', name: 'Français' },
  { code: 'ES', name: 'Español' },
  { code: 'IT', name: 'Italiano' },
  { code: 'PT', name: 'Português' },
  { code: 'RU', name: 'Русский' },
  { code: 'UK', name: 'Українська' },
  { code: 'PL', name: 'Polski' },
  { code: 'CS', name: 'Čeština' },
  { code: 'HU', name: 'Magyar' },
  { code: 'RO', name: 'Română' },
  { code: 'SV', name: 'Svenska' },
  { code: 'VI', name: 'Tiếng Việt' },
];

const INSTRUMENT_ICONS = [
  { id: 'guitar', label: 'Guitar', strings: ['E2', 'A2', 'D3', 'G3', 'B3', 'E4'] },
  { id: 'violin', label: 'Violin', strings: ['G3', 'D4', 'A4', 'E5'] },
  { id: 'cello', label: 'Cello', strings: ['C2', 'G2', 'D3', 'A3'] },
  { id: 'bass', label: 'Bass', strings: ['B0', 'E1', 'A1', 'D2', 'G2'] },
  { id: 'ukulele', label: 'Ukulele', strings: ['G4', 'C4', 'E4', 'A4'] },
  { id: 'doubleBass', label: 'Contrabass', strings: ['E1', 'A1', 'D2', 'G2'] },
  { id: 'piano', label: 'Chromatic', strings: ['C4', 'C#4', 'D4', 'D#4', 'E4', 'F4'] },
];

export function WorkflowMarqueeSection({ t }: WorkflowMarqueeSectionProps) {
  const [scanCount, setScanCount] = useState(0);
  const [selectedInst, setSelectedInst] = useState(INSTRUMENT_ICONS[0]);

  return (
    <section
      id="workflow"
      className="relative overflow-hidden border-t border-white/10 bg-[#07080A] py-24"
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

        {/* Two Workflow Cards */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
          {/* Card 1: Offline Audio Analyzer */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 0.2 }}
            className="flex flex-col justify-between rounded-2xl border border-white/10 bg-[#0C0E13] p-6"
          >
            <div>
              <div className="mb-4 flex items-center justify-between">
                <span className="inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#64B5F6]">
                  <FileAudio className="h-3.5 w-3.5" />
                  <span>{t.offline.badge}</span>
                </span>
                <button
                  type="button"
                  onClick={() => setScanCount((c) => c + 1)}
                  className="inline-flex items-center gap-1.5 rounded-lg border border-white/10 px-2.5 py-1 font-mono text-[11px] text-zinc-300 transition-colors hover:border-white/25 hover:text-white"
                >
                  <RefreshCw className="h-3 w-3" />
                  <span>{t.offline.analyzeBtn}</span>
                </button>
              </div>

              <h3 className="text-xl font-bold text-white">{t.offline.title}</h3>
              <p className="mt-2 text-sm text-zinc-400">{t.offline.desc}</p>

              {/* Static Pitch Timeline Simulation */}
              <div className="mt-5 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="mb-2 flex justify-between font-mono text-[10px] text-zinc-500">
                  <span>{t.offline.timelineLabel}</span>
                  <span>00:00.0 — 00:04.8</span>
                </div>

                {/* Waveform Bars + Animated Scanline */}
                <div className="relative h-28 overflow-hidden rounded-lg border border-white/5 bg-[#0A0D12] p-3">
                  <motion.div
                    key={scanCount}
                    initial={{ x: '-10%' }}
                    animate={{ x: '110%' }}
                    transition={{ duration: 2.2, ease: 'easeInOut' }}
                    className="pointer-events-none absolute inset-y-0 z-10 w-0.5 bg-[#66BB6A] shadow-[0_0_12px_#66BB6A]"
                  />

                  <svg viewBox="0 0 400 80" className="h-full w-full">
                    {/* Waveform amplitude bars */}
                    {Array.from({ length: 48 }).map((_, i) => {
                      const x = i * 8.3 + 2;
                      const amp = 10 + Math.abs(Math.sin(i * 0.45 + scanCount)) * 26;
                      return (
                        <rect
                          key={i}
                          x={x}
                          y={40 - amp / 2}
                          width="4"
                          height={amp}
                          rx="1.5"
                          fill="rgba(100, 181, 246, 0.28)"
                        />
                      );
                    })}
                    {/* Extracted static pitch trace */}
                    <motion.path
                      key={`trace-${scanCount}`}
                      d="M 4 46 Q 60 32, 120 40 T 240 38 T 360 40 L 396 40"
                      fill="none"
                      stroke="#66BB6A"
                      strokeWidth="2.2"
                      initial={{ pathLength: 0 }}
                      whileInView={{ pathLength: 1 }}
                      viewport={{ once: true }}
                      transition={{ duration: 1.5, ease: 'easeOut' }}
                    />
                  </svg>
                </div>
              </div>
            </div>

            <div className="mt-4 flex items-center justify-between border-t border-white/10 pt-4 font-mono text-xs text-zinc-400">
              <span>SAMPLE RATE: 44.1 kHz / 16-BIT PCM</span>
              <span className="inline-flex items-center gap-1.5 text-[#66BB6A]">
                <Download className="h-3.5 w-3.5" />
                {t.offline.exportBtn}
              </span>
            </div>
          </motion.div>

          {/* Card 2: Custom Instrument Editor */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 0.2 }}
            transition={{ delay: 0.08 }}
            className="flex flex-col justify-between rounded-2xl border border-white/10 bg-[#0C0E13] p-6"
          >
            <div>
              <div className="mb-4 flex items-center justify-between">
                <span className="inline-flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1 font-mono text-xs text-[#66BB6A]">
                  <Plus className="h-3.5 w-3.5" />
                  <span>{t.editor.badge}</span>
                </span>
              </div>

              <h3 className="text-xl font-bold text-white">{t.editor.title}</h3>
              <p className="mt-2 text-sm text-zinc-400">{t.editor.desc}</p>

              {/* 7 Bespoke Instrument Vector Icons Selector */}
              <div className="mt-5 grid grid-cols-7 gap-2">
                {INSTRUMENT_ICONS.map((inst) => {
                  const active = selectedInst.id === inst.id;
                  return (
                    <button
                      key={inst.id}
                      type="button"
                      onClick={() => setSelectedInst(inst)}
                      title={inst.label}
                      className={`flex flex-col items-center justify-center rounded-xl border p-2.5 transition-all ${
                        active
                          ? 'border-[#66BB6A] bg-[#66BB6A]/15 text-[#66BB6A]'
                          : 'border-white/10 bg-[#07080A] text-zinc-400 hover:border-white/25 hover:text-white'
                      }`}
                    >
                      <InstrumentVectorIcon id={inst.id} />
                    </button>
                  );
                })}
              </div>

              {/* Active Strings Preview */}
              <div className="mt-4 rounded-xl border border-white/10 bg-[#07080A] p-4">
                <div className="mb-2.5 flex items-center justify-between font-mono text-[10px] text-zinc-400">
                  <span>
                    {t.editor.stringsLabel}: {selectedInst.label}
                  </span>
                  <span className="text-[#66BB6A]">
                    {selectedInst.strings.length} STRINGS
                  </span>
                </div>
                <div className="flex flex-wrap gap-2">
                  {selectedInst.strings.map((note, idx) => (
                    <span
                      key={`${selectedInst.id}-${idx}`}
                      className="rounded-lg border border-white/15 bg-[#12151C] px-3 py-1.5 font-mono text-xs font-semibold text-white"
                    >
                      {note}
                    </span>
                  ))}
                </div>
              </div>
            </div>

            <div className="mt-4 flex items-center gap-2 border-t border-white/10 pt-4 font-mono text-xs text-zinc-400">
              <FolderInput className="h-3.5 w-3.5 text-[#64B5F6]" />
              <span>{t.editor.ioLabel}</span>
            </div>
          </motion.div>
        </div>

        {/* 16-Language Infinite Marquee */}
        <div className="mt-14 rounded-2xl border border-white/10 bg-[#0C0E13] py-6">
          <div className="mb-5 flex flex-col items-center justify-center px-4 text-center">
            <div className="inline-flex items-center gap-2 font-mono text-xs text-[#66BB6A]">
              <Globe2 className="h-4 w-4" />
              <span>{t.l10n.title}</span>
            </div>
            <p className="mt-1.5 max-w-2xl text-xs text-zinc-400">{t.l10n.desc}</p>
          </div>

          <div className="relative overflow-hidden">
            <div className="pointer-events-none absolute inset-y-0 left-0 z-10 w-16 bg-gradient-to-r from-[#0C0E13] to-transparent" />
            <div className="pointer-events-none absolute inset-y-0 right-0 z-10 w-16 bg-gradient-to-l from-[#0C0E13] to-transparent" />

            <div className="animate-marquee gap-3">
              {[...LANGUAGES, ...LANGUAGES].map((lang, idx) => (
                <div
                  key={`${lang.code}-${idx}`}
                  className="flex shrink-0 items-center gap-2 rounded-full border border-white/10 bg-[#07080A] px-4 py-2 font-mono text-xs"
                >
                  <span className="text-[#66BB6A]">{lang.code}</span>
                  <span className="text-zinc-200">{lang.name}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function InstrumentVectorIcon({ id }: { id: string }) {
  // Custom minimalist SVG silhouettes representing the 7 instrument categories
  switch (id) {
    case 'guitar':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <path d="M18 3l3 3-3 3-1.5-1.5-4.5 4.5a4.5 4.5 0 1 1-5 5 4.5 4.5 0 0 1 3.5-7.3l4.5-4.5L13.5 4 18 3z" />
        </svg>
      );
    case 'violin':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <path d="M19 3l2 2-3.5 3.5c1 2 .5 4.5-1.2 6.2a4.5 4.5 0 0 1-6.6 6 4.5 4.5 0 0 1 .5-6.6c1.7-1.7 4.2-2.2 6.2-1.2L19 3z" />
        </svg>
      );
    case 'cello':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <path d="M12 2v5m-2-3h4m-2 3c3 0 4.5 2 4 4.5-.4 1.8.8 2.8 1.5 4.2.9 1.9-.5 4.3-3.5 4.3h-4c-3 0-4.4-2.4-3.5-4.3.7-1.4 1.9-2.4 1.5-4.2C7.5 9 9 7 12 7zm0 13v2" />
        </svg>
      );
    case 'bass':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <path d="M20 3l1 3-3 2-5 5c1.5 2.5.5 5.8-2 7.2a4.5 4.5 0 0 1-6-6c1.4-2.5 4.7-3.5 7.2-2l5-5L20 3z" />
        </svg>
      );
    case 'ukulele':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <circle cx="9" cy="15" r="4.5" />
          <path d="M12.5 11.5L19 5l1.5 1.5-6.5 6.5" />
        </svg>
      );
    case 'doubleBass':
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <path d="M12 1v5m0 0c3.2 0 5 2.2 4.5 5-.4 2 1 3 1.8 4.8 1 2.2-.8 5.2-4.3 5.2h-4c-3.5 0-5.3-3-4.3-5.2.8-1.8 2.2-2.8 1.8-4.8-.5-2.8 1.3-5 4.5-5zm0 15v3" />
        </svg>
      );
    default:
      return (
        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.7">
          <rect x="3" y="5" width="18" height="14" rx="2" />
          <path d="M7 5v8m4-8v8m4-8v8m2 0v6M9 13v6m4-6v6" />
        </svg>
      );
  }
}
