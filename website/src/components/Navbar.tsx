import { Download, Globe } from 'lucide-react';
import { GithubIcon } from './GithubIcon';
import type { Locale, Translations } from '../i18n/translations';

interface NavbarProps {
  locale: Locale;
  onToggleLocale: () => void;
  t: Translations['nav'];
}

export function Navbar({ locale, onToggleLocale, t }: NavbarProps) {
  return (
    <header className="fixed top-0 inset-x-0 z-50 border-b border-white/10 bg-[#07080A]/80 backdrop-blur-xl">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        {/* Brand */}
        <a href="#hero" className="group flex items-center gap-3">
          <div className="relative flex h-8 w-8 items-center justify-center rounded-lg border border-white/15 bg-[#101216]">
            <span className="h-2.5 w-2.5 rounded-full bg-[#66BB6A] shadow-[0_0_12px_#66BB6A]" />
          </div>
          <div className="flex items-baseline gap-2">
            <span className="text-base font-semibold tracking-tight text-white">
              tuner<span className="text-[#66BB6A]">Next</span>
            </span>
            <span className="hidden rounded border border-white/10 bg-white/5 px-1.5 py-0.5 font-mono text-[10px] text-zinc-400 tabular-nums sm:inline-block">
              A4=440.00Hz
            </span>
          </div>
        </a>

        {/* Navigation Links */}
        <nav className="hidden items-center gap-7 text-xs font-medium tracking-wide text-zinc-400 md:flex">
          <a href="#showcase" className="transition-colors hover:text-white">
            {t.showcase}
          </a>
          <a href="#dsp" className="transition-colors hover:text-white">
            {t.dsp}
          </a>
          <a href="#temperaments" className="transition-colors hover:text-white">
            {t.temperaments}
          </a>
          <a href="#workflow" className="transition-colors hover:text-white">
            {t.workflow}
          </a>
        </nav>

        {/* Actions */}
        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={onToggleLocale}
            aria-label="Toggle language"
            className="inline-flex items-center gap-1.5 rounded-lg border border-white/10 bg-white/[0.03] px-2.5 py-1.5 font-mono text-xs text-zinc-300 transition-colors hover:border-white/25 hover:bg-white/[0.07] hover:text-white"
          >
            <Globe className="h-3.5 w-3.5 text-[#66BB6A]" />
            <span>{locale === 'zh' ? 'EN' : '中文'}</span>
          </button>

          <a
            href="https://github.com/huzongyao/tuner_flutter"
            target="_blank"
            rel="noreferrer"
            className="hidden items-center gap-1.5 rounded-lg border border-white/10 bg-white/[0.03] px-3 py-1.5 text-xs font-medium text-zinc-300 transition-colors hover:border-white/25 hover:text-white sm:inline-flex"
          >
            <GithubIcon className="h-3.5 w-3.5" />
            <span>{t.github}</span>
          </a>

          <a
            href="#download"
            className="inline-flex items-center gap-1.5 rounded-lg bg-[#66BB6A] px-3.5 py-1.5 text-xs font-semibold text-[#051407] transition-all hover:bg-[#76c77a] hover:shadow-[0_0_20px_rgba(102,187,106,0.35)]"
          >
            <Download className="h-3.5 w-3.5" />
            <span>{t.download}</span>
          </a>
        </div>
      </div>
    </header>
  );
}
