import math

def generate_tuner_svg(filename="tuner_icon.svg"):
    cx, cy = 256, 336
    r_outer = 176
    ticks_svg = []

    for deg in range(-60, 61, 10):
        rad = math.radians(deg)
        is_center = deg == 0
        is_major = deg % 30 == 0

        if is_center:
            r_in, r_out = 140, 180
            color, width = "#10B981", 8
        elif is_major:
            r_in, r_out = 144, r_outer
            color = "#F59E0B" if abs(deg) == 60 else "#94A3B8"
            width = 6
        else:
            r_in, r_out = 156, r_outer
            color, width = "#475569", 4

        x1 = cx + r_in * math.sin(rad)
        y1 = cy - r_in * math.cos(rad)
        x2 = cx + r_out * math.sin(rad)
        y2 = cy - r_out * math.cos(rad)

        extra = ' filter="url(#glow)"' if is_center else ""
        ticks_svg.append(
            f'    <line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" '
            f'stroke="{color}" stroke-width="{width}" stroke-linecap="round"{extra}/>'
        )

    ticks_block = "\n".join(ticks_svg)

    svg_content = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  <defs>
    <linearGradient id="bgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#1E293B"/>
      <stop offset="100%" stop-color="#0F172A"/>
    </linearGradient>
    <linearGradient id="needleGrad" x1="0%" y1="100%" x2="0%" y2="0%">
      <stop offset="0%" stop-color="#059669"/>
      <stop offset="100%" stop-color="#34D399"/>
    </linearGradient>
    <linearGradient id="arcGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#F59E0B" stop-opacity="0.35"/>
      <stop offset="50%" stop-color="#10B981" stop-opacity="0.65"/>
      <stop offset="100%" stop-color="#F59E0B" stop-opacity="0.35"/>
    </linearGradient>
    <filter id="glow" x="-40%" y="-40%" width="180%" height="180%">
      <feGaussianBlur stdDeviation="6" result="blur"/>
      <feMerge>
        <feMergeNode in="blur"/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
  </defs>

  <!-- 图标底板 -->
  <rect x="16" y="16" width="480" height="480" rx="112" fill="url(#bgGrad)" stroke="#334155" stroke-width="4"/>

  <!-- 顶部校准指示灯 -->
  <polygon points="256,128 242,104 270,104" fill="#34D399" filter="url(#glow)"/>

  <!-- 刻度轨道弧线 -->
  <path d="M 117.44 256 A 160 160 0 0 1 394.56 256" fill="none" stroke="url(#arcGrad)" stroke-width="6" stroke-linecap="round"/>

  <!-- 动态生成的刻度线 -->
  <g id="ticks">
{ticks_block}
  </g>

  <!-- 升降号标识 -->
  <text x="92" y="294" fill="#64748B" font-family="system-ui, -apple-system, sans-serif" font-size="34" font-weight="700" text-anchor="middle">♭</text>
  <text x="420" y="294" fill="#64748B" font-family="system-ui, -apple-system, sans-serif" font-size="34" font-weight="700" text-anchor="middle">♯</text>

  <!-- 调音指针（居中校准状态） -->
  <polygon points="249,336 263,336 258,170 254,170" fill="url(#needleGrad)" filter="url(#glow)"/>

  <!-- 指针中心轴 -->
  <circle cx="256" cy="336" r="28" fill="#0F172A" stroke="#334155" stroke-width="4"/>
  <circle cx="256" cy="336" r="16" fill="#1E293B"/>
  <circle cx="256" cy="336" r="7" fill="#34D399"/>

  <!-- 底部标准音徽标 -->
  <rect x="164" y="400" width="184" height="44" rx="22" fill="#0F172A" stroke="#334155" stroke-width="2.5"/>
  <text x="256" y="429" fill="#E2E8F0" font-family="ui-monospace, SFMono-Regular, Menlo, monospace" font-size="22" font-weight="600" letter-spacing="1.5" text-anchor="middle">A4 · 440Hz</text>
</svg>
'''
    with open(filename, "w", encoding="utf-8") as f:
        f.write(svg_content)
    print(f"已生成: {filename}")

if __name__ == "__main__":
    generate_tuner_svg()
