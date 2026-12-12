export type Locale = 'zh' | 'en';

export interface Translations {
  nav: {
    showcase: string;
    dsp: string;
    temperaments: string;
    workflow: string;
    github: string;
    download: string;
  };
  hero: {
    badge: string;
    titleLine1: string;
    titleLine2: string;
    subtitle: string;
    ctaPrimary: string;
    ctaSecondary: string;
    explore: string;
    lockedLabel: string;
    detectingLabel: string;
    stats: {
      temperaments: string;
      temperamentsSub: string;
      instruments: string;
      instrumentsSub: string;
      engines: string;
      enginesSub: string;
      languages: string;
      languagesSub: string;
    };
  };
  showcase: {
    eyebrow: string;
    title: string;
    subtitle: string;
    modeA: {
      tag: string;
      title: string;
      desc: string;
      bullets: string[];
    };
    modeB: {
      tag: string;
      title: string;
      desc: string;
      bullets: string[];
    };
    device: {
      instrumentMode: string;
      scientificMode: string;
      autoTarget: string;
      pitchHistory: string;
      oscilloscope: string;
      spectrum: string;
      autocorrelation: string;
      guitarLabel: string;
    };
  };
  dsp: {
    eyebrow: string;
    title: string;
    subtitle: string;
    multiEngine: {
      title: string;
      subtitle: string;
      desc: string;
      algos: {
        pyin: { name: string; tag: string; desc: string };
        mpm: { name: string; tag: string; desc: string };
        twm: { name: string; tag: string; desc: string };
      };
    };
    inharmonicity: {
      title: string;
      desc: string;
      stiffnessLabel: string;
      ideal: string;
      stretched: string;
    };
    pipeline: {
      title: string;
      desc: string;
      nodes: [string, string, string];
      latency: string;
    };
    filtering: {
      title: string;
      desc: string;
      rawLabel: string;
      smoothedLabel: string;
    };
  };
  temperaments: {
    eyebrow: string;
    title: string;
    subtitle: string;
    circle: {
      title: string;
      desc: string;
      scalaBadge: string;
      rootLabel: string;
      deviationsLabel: string;
    };
    stretch: {
      title: string;
      desc: string;
      hoverHint: string;
      bass: string;
      mid: string;
      treble: string;
    };
  };
  workflow: {
    eyebrow: string;
    title: string;
    subtitle: string;
    offline: {
      title: string;
      badge: string;
      desc: string;
      analyzeBtn: string;
      exportBtn: string;
      timelineLabel: string;
    };
    editor: {
      title: string;
      badge: string;
      desc: string;
      stringsLabel: string;
      ioLabel: string;
    };
    l10n: {
      title: string;
      desc: string;
    };
  };
  footer: {
    title: string;
    subtitle: string;
    download: string;
    github: string;
    license: string;
    version: string;
    builtWith: string;
  };
}

export const translations: Record<Locale, Translations> = {
  zh: {
    nav: {
      showcase: '双模界面',
      dsp: '声学引擎',
      temperaments: '律制与微分音',
      workflow: '工作流生态',
      github: 'GitHub',
      download: '下载应用',
    },
    hero: {
      badge: '开源跨平台专业声学调音器 · Flutter & Material 3',
      titleLine1: '精密声学仪器',
      titleLine2: '归于零音分锁定',
      subtitle:
        '融合 pYIN、MPM 与 TWM 多算法音高检测引擎、86 种预置律制与 Scala 微调生态，为演奏家、制琴师与声学研究者打造毫秒级响应的跨平台调音体验。',
      ctaPrimary: '获取 tunerNext v1.0.1',
      ctaSecondary: '查看 GitHub 源码',
      explore: '向下探索声学引擎',
      lockedLabel: 'IN TUNE · 音准锁定',
      detectingLabel: 'SIGNAL LOCKING · 采样收敛中',
      stats: {
        temperaments: '86',
        temperamentsSub: '19 种历史律制 + 68 种 EDO',
        instruments: '15+',
        instrumentsSub: '预置乐器与自定义定弦',
        engines: '5',
        enginesSub: 'pYIN / MPM / TWM / Jacobsen',
        languages: '16',
        languagesSub: '原生多语言本地化支持',
      },
    },
    showcase: {
      eyebrow: 'DUAL-MODE INTERFACE',
      title: '从舞台调音到实验室声学分析，一滑即达',
      subtitle:
        '滚动页面，观察 tunerNext 如何从直观的「乐器调音模式」无缝变形为硬核的「科学模式」三联仪表盘。',
      modeA: {
        tag: 'STAGE A · 乐器调音模式',
        title: '自动目标弦位识别与实时五线谱',
        desc: '无论是标准六弦吉他还是冷门古乐器，Auto Target Detection 毫秒级锁定最接近的琴弦，配合高帧率音高历史轨迹曲线与五线谱视图，让调音过程一目了然。',
        bullets: [
          '自动目标音符与弦位高亮（Auto Target Detection）',
          '内置 Gonville 音乐字体渲染高精度五线谱（Note Staff）',
          '可调移动平均与音高历史轨迹（Pitch History）',
        ],
      },
      modeB: {
        tag: 'STAGE B · 科学声学模式',
        title: '示波器、FFT 频谱与自相关三联实时透视',
        desc: '一键切换科学模式，直接检视底层信号处理管线的真实输出：时域波形、谐波峰值标注频谱与自相关周期函数，专为泛音校准与声学诊断而生。',
        bullets: [
          '实时时域示波器（Oscilloscope）与汉明/汉恩窗加权',
          'FFT 功率谱（Power Spectrum）基频与高次谐波峰值追踪',
          '自相关函数（Autocorrelation / NSDF）周期性验证',
        ],
      },
      device: {
        instrumentMode: '乐器模式',
        scientificMode: '科学模式',
        autoTarget: '自动锁定 · 第 5 弦 A2',
        pitchHistory: '音高历史轨迹 (Pitch History)',
        oscilloscope: '时域示波器 (Oscilloscope)',
        spectrum: 'FFT 功率谱 (Power Spectrum)',
        autocorrelation: '自相关函数 (Autocorrelation)',
        guitarLabel: '六弦吉他 · EADGBE',
      },
    },
    dsp: {
      eyebrow: 'MULTI-ENGINE DSP CORE',
      title: '专为复杂泛音与低音域打造的硬核 DSP 引擎',
      subtitle:
        '普通调音器在低音贝斯或强泛音钢琴上容易发生八度跳变。tunerNext 提供多种可切换算法与物理建模补偿。',
      multiEngine: {
        title: '多算法音高检测矩阵',
        subtitle: 'pYIN · MPM · TWM',
        desc: '根据乐器声学特性自由切换核心算法，兼顾瞬态响应、抗八度误判与缺失基频重建。',
        algos: {
          pyin: {
            name: 'pYIN 概率连续追踪',
            tag: 'Viterbi 路径平滑',
            desc: '基于隐马尔可夫模型的多候选概率追踪，在颤音与复杂声学环境下保持时间连续性。',
          },
          mpm: {
            name: 'MPM (McLeod Pitch Method)',
            tag: 'NSDF 首峰锁定',
            desc: '归一化平方差函数配合首峰阈值筛选，彻底消除吉他与贝斯常见的八度跳变错误。',
          },
          twm: {
            name: 'TWM 双向失配匹配',
            tag: '谐波双向校验',
            desc: '同时评估测量谱峰与理论谐波序列的失配度，在基频缺失或强泛音下依然精准。',
          },
        },
      },
      inharmonicity: {
        title: '非谐性检测与补偿 (Inharmonicity)',
        desc: '真实琴弦具有物理刚度 B，导致高次谐波频率高于整数倍（fₙ = n·f₀·√(1 + B·n²)）。tunerNext 实时建模谐波偏移，避免高音区调音偏低。',
        stiffnessLabel: '琴弦刚度系数 B',
        ideal: '理想谐波 (B=0)',
        stretched: '真实刚度偏移',
      },
      pipeline: {
        title: '零卡顿 Isolate 音频管线',
        desc: '音频采集与 FFT/pYIN 重度运算完全隔离在独立 Dart Isolate 中，主线程专注 60fps Canvas 渲染。',
        nodes: ['RingBuffer 环形缓冲', 'Isolate DSP 隔离运算', '60fps UI 渲染'],
        latency: '零主线程阻塞 · 确定性内存分配',
      },
      filtering: {
        title: '信号质量与自适应平滑',
        desc: '结合 Acoustic Weighting（声学权重）与 Cents Pitch Smoother，滤除瞬态拨弦杂波，输出如水银般稳定的音分读数。',
        rawLabel: '原始瞬态抖动',
        smoothedLabel: 'Smoother 平滑锁定',
      },
    },
    temperaments: {
      eyebrow: 'BEYOND 12-TET',
      title: '超越十二平均律：历史律制、Scala 与拉伸调音',
      subtitle:
        '内置 19 种经典欧洲历史律制与 5–72 EDO 全系列等分律，支持 .scl / .kbm 微调文件与钢琴 Railsback 拉伸曲线。',
      circle: {
        title: '五度圈与 86 种预置律制',
        desc: '点击下方律制标签，实时观察五度圈几何结构与各音级相对 12-TET 的音分偏差（¢）变化。',
        scalaBadge: '支持 Scala (.scl / .kbm) 导入导出',
        rootLabel: '主音参考: C4',
        deviationsLabel: '相对 12-TET 偏差 (cents)',
      },
      stretch: {
        title: 'Railsback 拉伸调音曲线',
        desc: '受钢琴琴弦非谐性影响，标准调音需在低音区适度偏低、高音区适度偏高。沿曲线滑动查看各八度典型音分偏移。',
        hoverHint: '在曲线上移动鼠标检视各音区偏移',
        bass: '低音区 (A0)',
        mid: '中音区 (A4)',
        treble: '高音区 (C8)',
      },
    },
    workflow: {
      eyebrow: 'OFFLINE ANALYSIS & ECOSYSTEM',
      title: '从离线声学分析到全球 16 种语言原生支持',
      subtitle: '不只是实时调音器，更是完整的便携式声学工作台。',
      offline: {
        title: '离线音频分析器 (Offline Analyzer)',
        badge: 'STATIC PITCH TIMELINE',
        desc: '导入本地录音文件，逐帧生成高分辨率静态音高时间轴，支持标注偏差区间并导出标准 WAV 校准音频。',
        analyzeBtn: '重新扫描波形',
        exportBtn: '导出 WAV 报告',
        timelineLabel: '音高偏差时间轴 (Hz / Cents)',
      },
      editor: {
        title: '自定义乐器编辑器',
        badge: '7 种专属矢量图标',
        desc: '自由增删琴弦音高、选择吉他/小提琴/大提琴等 7 套精绘乐器图标，并支持文件导入/导出与团队分享。',
        stringsLabel: '当前定弦配置',
        ioLabel: '支持 JSON 备份、追加/替换列表导入',
      },
      l10n: {
        title: '16 种语言原生本地化',
        desc: '完整适配中、英、日、德、法、西、意、葡、俄等 16 种语言与多套记谱法（国际标准 / 唱名法 / 德式记谱）。',
      },
    },
    footer: {
      title: '声波归于平静，精准始于此刻',
      subtitle: '基于 GPLv3 开源协议发布，支持 Android、iOS、macOS、Linux 与 Windows。',
      download: '立即下载 v1.0.1',
      github: '访问 GitHub 仓库',
      license: 'GPLv3 开源许可',
      version: '当前版本 v1.0.1+2',
      builtWith: '由 Flutter, Dart & Material Design 3 驱动',
    },
  },
  en: {
    nav: {
      showcase: 'Dual Mode',
      dsp: 'DSP Core',
      temperaments: 'Temperaments',
      workflow: 'Workflow',
      github: 'GitHub',
      download: 'Download',
    },
    hero: {
      badge: 'Open-Source Cross-Platform Acoustic Tuner · Flutter & Material 3',
      titleLine1: 'Precision Acoustics',
      titleLine2: 'Locked to Zero Cents',
      subtitle:
        'Powered by pYIN, MPM, and TWM multi-engine pitch detection, 86 predefined temperaments, and Scala (.scl/.kbm) microtonal support for musicians, luthiers, and acoustic researchers.',
      ctaPrimary: 'Get tunerNext v1.0.1',
      ctaSecondary: 'View on GitHub',
      explore: 'Scroll to explore DSP engine',
      lockedLabel: 'IN TUNE · ZERO-CENT LOCK',
      detectingLabel: 'SIGNAL LOCKING · CONVERGING',
      stats: {
        temperaments: '86',
        temperamentsSub: '19 Historical + 68 EDO Scales',
        instruments: '15+',
        instrumentsSub: 'Built-in & Custom Tunings',
        engines: '5',
        enginesSub: 'pYIN / MPM / TWM / Jacobsen',
        languages: '16',
        languagesSub: 'Native Localized Languages',
      },
    },
    showcase: {
      eyebrow: 'DUAL-MODE INTERFACE',
      title: 'From Stage Tuning to Lab-Grade Acoustic Analysis',
      subtitle:
        'Scroll to watch tunerNext seamlessly morph from an intuitive Instrument Tuning view into a 3-panel Scientific Mode oscilloscope.',
      modeA: {
        tag: 'STAGE A · INSTRUMENT TUNING',
        title: 'Auto Target Detection & Live Note Staff',
        desc: 'Whether tuning a 6-string guitar or a historical string instrument, Auto Target Detection locks onto the nearest string in milliseconds alongside a Gonville-rendered note staff and scrolling pitch history.',
        bullets: [
          'Automatic string & target note locking (Auto Target Detection)',
          'High-precision musical staff rendered with Gonville font',
          'Configurable moving average & continuous Pitch History trace',
        ],
      },
      modeB: {
        tag: 'STAGE B · SCIENTIFIC MODE',
        title: 'Oscilloscope, FFT Spectrum & Autocorrelation',
        desc: 'Switch into Scientific Mode to inspect the raw DSP pipeline: time-domain waveform, harmonic peak-annotated FFT power spectrum, and autocorrelation periodicity function.',
        bullets: [
          'Real-time time-domain Oscilloscope with Hamming/Hann windowing',
          'FFT Power Spectrum with fundamental & harmonic peak markers',
          'Autocorrelation / NSDF periodicity verification curve',
        ],
      },
      device: {
        instrumentMode: 'Instrument',
        scientificMode: 'Scientific',
        autoTarget: 'Auto Target · String 5 (A2)',
        pitchHistory: 'Pitch History',
        oscilloscope: 'Time-Domain Oscilloscope',
        spectrum: 'FFT Power Spectrum',
        autocorrelation: 'Autocorrelation Function',
        guitarLabel: '6-String Guitar · EADGBE',
      },
    },
    dsp: {
      eyebrow: 'MULTI-ENGINE DSP CORE',
      title: 'Hardcore DSP Engineered for Rich Overtones & Deep Bass',
      subtitle:
        'Conventional tuners suffer from octave jumps on bass strings and pianos. tunerNext pairs switchable pitch engines with physical string modeling.',
      multiEngine: {
        title: 'Multi-Algorithm Pitch Matrix',
        subtitle: 'pYIN · MPM · TWM',
        desc: 'Select the optimal frequency tracking engine for your instrument—balancing transient speed, octave immunity, and missing-fundamental recovery.',
        algos: {
          pyin: {
            name: 'pYIN Probabilistic Tracking',
            tag: 'Viterbi Continuity',
            desc: 'Hidden Markov multi-candidate tracking that preserves temporal continuity through vibrato and noisy transients.',
          },
          mpm: {
            name: 'MPM (McLeod Pitch Method)',
            tag: 'NSDF First-Peak',
            desc: 'Normalized Square Difference Function with first-peak selection to eliminate octave errors on plucked strings.',
          },
          twm: {
            name: 'TWM Two-Way Mismatch',
            tag: 'Harmonic Matching',
            desc: 'Bidirectional spectral peak matching with inharmonicity compensation—excels when fundamentals are weak or missing.',
          },
        },
      },
      inharmonicity: {
        title: 'Inharmonicity Compensation',
        desc: 'Real string stiffness B stretches overtones sharper than integer multiples (fₙ = n·f₀·√(1 + B·n²)). tunerNext models this shift to keep upper registers true.',
        stiffnessLabel: 'String Stiffness B',
        ideal: 'Ideal Harmonic (B=0)',
        stretched: 'Stiff String Shift',
      },
      pipeline: {
        title: 'Zero-Jank Isolate Pipeline',
        desc: 'Audio capture and heavy FFT/pYIN math run in an isolated Dart Isolate, keeping the UI thread free for 60fps Canvas rendering.',
        nodes: ['RingBuffer', 'Isolate DSP', '60fps UI'],
        latency: 'Zero UI-thread blocking · Deterministic buffers',
      },
      filtering: {
        title: 'Signal Quality & Smoothing',
        desc: 'Acoustic Weighting paired with Cents Pitch Smoother filters pluck transients into a rock-steady cents readout.',
        rawLabel: 'Raw Transient Jitter',
        smoothedLabel: 'Smoother Lock',
      },
    },
    temperaments: {
      eyebrow: 'BEYOND 12-TET',
      title: 'Historical Temperaments, Scala & Stretch Tuning',
      subtitle:
        'Explore 19 classical historical temperaments, 68 EDO divisions (5–72 EDO), .scl / .kbm Scala files, and piano Railsback stretch curves.',
      circle: {
        title: 'Circle of Fifths & 86 Predefined Scales',
        desc: 'Switch temperaments below to inspect how the Circle of Fifths geometry and per-note cents deviations from 12-TET shift in real time.',
        scalaBadge: 'Scala (.scl / .kbm) Import & Export',
        rootLabel: 'Reference Root: C4',
        deviationsLabel: 'Deviation vs 12-TET (cents)',
      },
      stretch: {
        title: 'Railsback Stretch Tuning Curve',
        desc: 'Due to piano string inharmonicity, bass notes are tuned slightly flat and treble notes sharp. Scrub across the curve to inspect octave offsets.',
        hoverHint: 'Hover along the curve to inspect octave offsets',
        bass: 'Bass (A0)',
        mid: 'Center (A4)',
        treble: 'Treble (C8)',
      },
    },
    workflow: {
      eyebrow: 'OFFLINE ANALYSIS & ECOSYSTEM',
      title: 'Offline Audio Analysis & 16-Language Native Support',
      subtitle: 'More than a live tuner—a complete portable acoustic workbench.',
      offline: {
        title: 'Offline Audio Analyzer',
        badge: 'STATIC PITCH TIMELINE',
        desc: 'Load recorded audio to generate a high-resolution static pitch timeline, inspect intonation drift, and export calibrated WAV files.',
        analyzeBtn: 'Re-scan Waveform',
        exportBtn: 'Export WAV',
        timelineLabel: 'Pitch Deviation Timeline (Hz / Cents)',
      },
      editor: {
        title: 'Custom Instrument Editor',
        badge: '7 Bespoke Vector Icons',
        desc: 'Add or remove custom strings, pick from 7 dedicated instrument icons (guitar, violin, cello, bass, etc.), and import/export tuning databases.',
        stringsLabel: 'Active String Configuration',
        ioLabel: 'Supports file import/export & list merge',
      },
      l10n: {
        title: '16 Native Languages',
        desc: 'Fully localized across 16 languages with Regional, Solfège (Do-Re-Mi), and International notation systems.',
      },
    },
    footer: {
      title: 'Waves Settle. Precision Remains.',
      subtitle: 'Open-source under GPLv3. Built for Android, iOS, macOS, Linux, and Windows.',
      download: 'Download v1.0.1',
      github: 'View on GitHub',
      license: 'GPLv3 License',
      version: 'Version 1.0.1+2',
      builtWith: 'Powered by Flutter, Dart & Material Design 3',
    },
  },
};
