#!/usr/bin/env python3
"""Generate 25 animated SVG avatars for Polyglot AI Tweeting characters.
All Bitcoin/crypto world themed.
Output: /Polyglot.fi/src/polyglot_ai_tweeting_frontend/public/pat/thumbs/*.svg
"""
import os, textwrap

OUT = "/Polyglot.fi/src/polyglot_ai_tweeting_frontend/public/pat/thumbs"
os.makedirs(OUT, exist_ok=True)

# ─────────────────────────────────────────────────────────────────────────────
# SHARED HELPERS
# ─────────────────────────────────────────────────────────────────────────────
def svg(slug, body):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200">
  <defs>
    <radialGradient id="bg" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#1a1a2e"/>
      <stop offset="100%" stop-color="#0d0d1a"/>
    </radialGradient>
    <style>
      .float {{ animation: float 3s ease-in-out infinite; transform-origin: 100px 100px; }}
      .blink {{ animation: blink 4s step-end infinite; }}
      .pulse {{ animation: pulse 2s ease-in-out infinite; transform-origin: 100px 100px; }}
      .spin  {{ animation: spin 6s linear infinite; transform-origin: 100px 100px; }}
      .laser {{ animation: laser 1.5s ease-in-out infinite alternate; }}
      .shake {{ animation: shake 0.5s ease-in-out infinite alternate; }}
      @keyframes float {{ 0%,100% {{ transform: translateY(0); }} 50% {{ transform: translateY(-6px); }} }}
      @keyframes blink {{ 0%,95%,100% {{ opacity:1; }} 96%,99% {{ opacity:0; }} }}
      @keyframes pulse {{ 0%,100% {{ transform: scale(1); }} 50% {{ transform: scale(1.04); }} }}
      @keyframes spin  {{ from {{ transform: rotate(0deg); }} to {{ transform: rotate(360deg); }} }}
      @keyframes laser {{ 0% {{ opacity:0.6; filter:blur(1px); }} 100% {{ opacity:1; filter:blur(0); }} }}
      @keyframes shake {{ 0% {{ transform: rotate(-1deg); }} 100% {{ transform: rotate(1deg); }} }}
    </style>
  </defs>
  <!-- background -->
  <rect width="200" height="200" rx="20" fill="url(#bg)"/>
  {body}
</svg>'''

def write(slug, body):
    path = f"{OUT}/{slug}.svg"
    with open(path, "w") as f:
        f.write(svg(slug, body))
    print(f"  wrote {path}")

# ─────────────────────────────────────────────────────────────────────────────
# 1  TRUMP  – orange tan, blonde hair, red tie, suit
# ─────────────────────────────────────────────────────────────────────────────
write("char_001", '''
  <g class="float">
    <!-- suit -->
    <rect x="55" y="130" width="90" height="65" rx="8" fill="#1a237e"/>
    <!-- shirt + tie -->
    <polygon points="100,128 88,155 100,165 112,155" fill="#e53935"/>
    <rect x="94" y="128" width="12" height="30" fill="white"/>
    <!-- neck -->
    <rect x="88" y="115" width="24" height="20" rx="4" fill="#e8914a"/>
    <!-- head -->
    <ellipse cx="100" cy="95" rx="38" ry="42" fill="#e8914a"/>
    <!-- hair - iconic swoosh -->
    <ellipse cx="100" cy="58" rx="38" ry="18" fill="#f5c842"/>
    <path d="M62 62 Q80 45 100 55 Q120 45 138 62 Q120 52 100 60 Q80 52 62 62Z" fill="#e6b800"/>
    <!-- eyes -->
    <ellipse cx="86" cy="92" rx="7" ry="6" fill="white" class="blink"/>
    <ellipse cx="114" cy="92" rx="7" ry="6" fill="white" class="blink"/>
    <circle cx="86" cy="93" r="4" fill="#3a2a1a"/>
    <circle cx="114" cy="93" r="4" fill="#3a2a1a"/>
    <circle cx="87" cy="91" r="1.5" fill="white"/>
    <circle cx="115" cy="91" r="1.5" fill="white"/>
    <!-- eyebrows -->
    <rect x="78" y="83" width="16" height="4" rx="2" fill="#c9a800" transform="rotate(-5,86,85)"/>
    <rect x="106" y="83" width="16" height="4" rx="2" fill="#c9a800" transform="rotate(5,114,85)"/>
    <!-- mouth – pucker -->
    <path d="M87 112 Q100 122 113 112 Q100 116 87 112Z" fill="#c0623a"/>
    <!-- Bitcoin badge -->
    <circle cx="158" cy="42" r="18" fill="#f7931a" class="pulse"/>
    <text x="158" y="48" text-anchor="middle" font-size="18" font-weight="bold" fill="white">₿</text>
    <!-- label -->
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f5c842" font-family="sans-serif" font-weight="bold">TRUMP</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 2  SATOSHI  – mysterious hooded figure, unknown face
# ─────────────────────────────────────────────────────────────────────────────
write("char_002", '''
  <g class="float">
    <!-- robe -->
    <path d="M50 200 Q55 140 100 128 Q145 140 150 200Z" fill="#1b1b2f"/>
    <!-- hood shadow -->
    <ellipse cx="100" cy="90" rx="45" ry="50" fill="#111128"/>
    <ellipse cx="100" cy="78" rx="38" ry="35" fill="#0d0d1a"/>
    <!-- question mark face -->
    <text x="100" y="90" text-anchor="middle" font-size="36" fill="#f7931a" class="pulse" font-family="monospace" font-weight="bold">?</text>
    <!-- glowing eyes in dark -->
    <ellipse cx="86" cy="72" rx="5" ry="3" fill="#f7931a" class="laser"/>
    <ellipse cx="114" cy="72" rx="5" ry="3" fill="#f7931a" class="laser"/>
    <!-- floating Bitcoin symbols -->
    <text x="40" y="50" font-size="14" fill="#f7931a" opacity="0.6" class="pulse">₿</text>
    <text x="150" y="60" font-size="14" fill="#f7931a" opacity="0.5" class="pulse">₿</text>
    <text x="95" y="30" font-size="12" fill="#f7931a" opacity="0.4" class="pulse">₿</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f7931a" font-family="sans-serif" font-weight="bold">SATOSHI</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 3  BITCOIN BULL  – bull head, laser eyes, BTC symbol on chest
# ─────────────────────────────────────────────────────────────────────────────
write("char_003", '''
  <g class="float">
    <!-- body -->
    <ellipse cx="100" cy="148" rx="48" ry="42" fill="#8B4513"/>
    <!-- BTC on chest -->
    <circle cx="100" cy="148" r="20" fill="#f7931a" class="pulse"/>
    <text x="100" y="155" text-anchor="middle" font-size="20" font-weight="bold" fill="white">₿</text>
    <!-- neck -->
    <rect x="82" y="110" width="36" height="22" rx="4" fill="#8B4513"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="42" ry="36" fill="#a0522d"/>
    <!-- horns -->
    <path d="M60 72 Q48 42 62 38 Q68 52 74 68Z" fill="#5c3317"/>
    <path d="M140 72 Q152 42 138 38 Q132 52 126 68Z" fill="#5c3317"/>
    <!-- laser eyes -->
    <ellipse cx="84" cy="86" rx="9" ry="7" fill="white"/>
    <ellipse cx="116" cy="86" rx="9" ry="7" fill="white"/>
    <ellipse cx="84" cy="87" rx="6" ry="5" fill="#ff0000" class="laser"/>
    <ellipse cx="116" cy="87" rx="6" ry="5" fill="#ff0000" class="laser"/>
    <!-- laser beams -->
    <line x1="84" y1="87" x2="0" y2="100" stroke="#ff0000" stroke-width="2" opacity="0.8" class="laser"/>
    <line x1="116" y1="87" x2="200" y2="100" stroke="#ff0000" stroke-width="2" opacity="0.8" class="laser"/>
    <!-- nose ring -->
    <ellipse cx="100" cy="102" rx="8" ry="4" fill="none" stroke="#f7931a" stroke-width="2"/>
    <!-- nostrils -->
    <ellipse cx="92" cy="101" rx="3" ry="3" fill="#5c3317"/>
    <ellipse cx="108" cy="101" rx="3" ry="3" fill="#5c3317"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f7931a" font-family="sans-serif" font-weight="bold">BITCOIN BULL</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 4  VITALIK  – thin nerd, ETH diamond, big eyes
# ─────────────────────────────────────────────────────────────────────────────
write("char_004", '''
  <g class="float">
    <!-- body (slim) -->
    <rect x="72" y="128" width="56" height="62" rx="8" fill="#627eea"/>
    <!-- ETH diamond on shirt -->
    <polygon points="100,134 110,148 100,155 90,148" fill="white" class="pulse"/>
    <polygon points="100,148 110,148 100,165 90,148" fill="#c0c8f8" class="pulse"/>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#ffe0bd"/>
    <!-- head (oval) -->
    <ellipse cx="100" cy="90" rx="35" ry="40" fill="#ffe0bd"/>
    <!-- hair (dark, slightly messy) -->
    <ellipse cx="100" cy="56" rx="35" ry="20" fill="#2c1810"/>
    <!-- ears -->
    <ellipse cx="65" cy="90" rx="7" ry="10" fill="#ffe0bd"/>
    <ellipse cx="135" cy="90" rx="7" ry="10" fill="#ffe0bd"/>
    <!-- large nerdy glasses -->
    <rect x="70" y="82" width="24" height="18" rx="8" fill="none" stroke="#333" stroke-width="3"/>
    <rect x="106" y="82" width="24" height="18" rx="8" fill="none" stroke="#333" stroke-width="3"/>
    <line x1="94" y1="91" x2="106" y2="91" stroke="#333" stroke-width="2"/>
    <!-- eyes behind glasses -->
    <circle cx="82" cy="91" r="7" fill="white" class="blink"/>
    <circle cx="118" cy="91" r="7" fill="white" class="blink"/>
    <circle cx="82" cy="92" r="4" fill="#3d2b1f"/>
    <circle cx="118" cy="92" r="4" fill="#3d2b1f"/>
    <!-- mouth (slight smile) -->
    <path d="M88 112 Q100 120 112 112" stroke="#c08060" stroke-width="2.5" fill="none"/>
    <!-- floating ETH diamonds -->
    <polygon points="155,35 162,48 155,54 148,48" fill="#627eea" class="pulse" opacity="0.8"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#627eea" font-family="sans-serif" font-weight="bold">VITALIK</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 5  MICHAEL SAYLOR  – suit, BTC chart going up, smug grin
# ─────────────────────────────────────────────────────────────────────────────
write("char_005", '''
  <g class="float">
    <!-- suit -->
    <rect x="55" y="130" width="90" height="65" rx="8" fill="#1a1a2e"/>
    <polygon points="100,128 90,155 100,158 110,155" fill="#f7931a"/>
    <rect x="94" y="128" width="12" height="26" fill="white"/>
    <!-- neck -->
    <rect x="87" y="113" width="26" height="20" rx="4" fill="#d4a574"/>
    <!-- head -->
    <ellipse cx="100" cy="92" rx="36" ry="38" fill="#d4a574"/>
    <!-- hair (dark receding) -->
    <path d="M64 80 Q100 55 136 80 Q120 68 100 70 Q80 68 64 80Z" fill="#1a1a1a"/>
    <!-- confident smile / smirk -->
    <path d="M84 112 Q100 124 116 112" stroke="#b07030" stroke-width="3" fill="none"/>
    <!-- eyes (confident) -->
    <ellipse cx="85" cy="90" rx="8" ry="7" fill="white" class="blink"/>
    <ellipse cx="115" cy="90" rx="8" ry="7" fill="white" class="blink"/>
    <circle cx="85" cy="91" r="4" fill="#2a1a0a"/>
    <circle cx="115" cy="91" r="4" fill="#2a1a0a"/>
    <!-- chart going up (holding a tablet) -->
    <rect x="130" y="80" width="48" height="36" rx="4" fill="#0d0d1a" stroke="#f7931a" stroke-width="1.5"/>
    <polyline points="135,110 142,102 150,106 158,94 166,88 170,82" stroke="#f7931a" stroke-width="2" fill="none" class="pulse"/>
    <!-- chart arrow -->
    <text x="168" y="84" font-size="10" fill="#f7931a">↑</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f7931a" font-family="sans-serif" font-weight="bold">SAYLOR</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 6  ELON MUSK  – smirk, DOGE + rocket
# ─────────────────────────────────────────────────────────────────────────────
write("char_006", '''
  <g class="float">
    <!-- dark tshirt -->
    <rect x="58" y="128" width="84" height="65" rx="8" fill="#1c1c1c"/>
    <!-- Tesla T on shirt -->
    <text x="100" y="162" text-anchor="middle" font-size="22" fill="#e31937" font-weight="bold" class="pulse">𝕏</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f0d5b4"/>
    <!-- head -->
    <ellipse cx="100" cy="91" rx="36" ry="38" fill="#f0d5b4"/>
    <!-- short dark hair -->
    <ellipse cx="100" cy="60" rx="33" ry="16" fill="#1a1a1a"/>
    <!-- smirk -->
    <path d="M86 113 Q100 122 114 113 Q108 120 100 118 Q92 120 86 113Z" fill="#c08040"/>
    <!-- eyes (mischievous) -->
    <ellipse cx="85" cy="89" rx="8" ry="7" fill="white" class="blink"/>
    <ellipse cx="115" cy="89" rx="8" ry="7" fill="white" class="blink"/>
    <circle cx="86" cy="90" r="4.5" fill="#2a1a0a"/>
    <circle cx="116" cy="90" r="4.5" fill="#2a1a0a"/>
    <!-- rocket ship floating nearby -->
    <g class="pulse" transform="translate(148,25)">
      <ellipse cx="12" cy="18" rx="8" ry="16" fill="#888"/>
      <polygon points="4,26 12,2 20,26" fill="#aaa"/>
      <rect x="6" y="30" width="12" height="6" rx="2" fill="#f7931a"/>
      <ellipse cx="12" cy="18" rx="4" ry="5" fill="#4fc3f7"/>
    </g>
    <!-- Doge coin -->
    <circle cx="40" cy="40" r="18" fill="#c6a827" class="spin"/>
    <text x="40" y="46" text-anchor="middle" font-size="14" font-weight="bold" fill="white">Ð</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#aaa" font-family="sans-serif" font-weight="bold">ELON</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 7  DOGE  – Shiba Inu, "wow" "such coin" text
# ─────────────────────────────────────────────────────────────────────────────
write("char_007", '''
  <g class="float">
    <!-- body -->
    <ellipse cx="100" cy="152" rx="50" ry="42" fill="#e8c97a"/>
    <!-- tail -->
    <path d="M145 140 Q175 110 168 90 Q162 108 150 130Z" fill="#e8c97a"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="46" ry="42" fill="#f0d894"/>
    <!-- ears -->
    <path d="M58 70 Q50 40 70 48 Q66 62 68 75Z" fill="#e8c97a"/>
    <path d="M142 70 Q150 40 130 48 Q134 62 132 75Z" fill="#e8c97a"/>
    <!-- inner ears -->
    <path d="M62 70 Q56 50 70 54 Q67 64 68 72Z" fill="#c8907a"/>
    <path d="M138 70 Q144 50 130 54 Q133 64 132 72Z" fill="#c8907a"/>
    <!-- eyes -->
    <circle cx="82" cy="82" r="10" fill="white" class="blink"/>
    <circle cx="118" cy="82" r="10" fill="white" class="blink"/>
    <circle cx="83" cy="83" r="6" fill="#2a1a0a"/>
    <circle cx="119" cy="83" r="6" fill="#2a1a0a"/>
    <circle cx="84" cy="81" r="2" fill="white"/>
    <circle cx="120" cy="81" r="2" fill="white"/>
    <!-- snout -->
    <ellipse cx="100" cy="103" rx="18" ry="12" fill="#e8b87a"/>
    <ellipse cx="100" cy="100" rx="6" ry="4" fill="#1a1a1a"/>
    <!-- mouth -->
    <path d="M88 110 Q100 118 112 110" stroke="#c08060" stroke-width="2" fill="none"/>
    <!-- wow text -->
    <text x="155" y="55" font-size="13" fill="#c6a827" font-family="sans-serif" font-weight="bold" transform="rotate(-15,155,55)">wow</text>
    <text x="28" y="65" font-size="11" fill="#c6a827" font-family="sans-serif" font-weight="bold" transform="rotate(10,28,65)">such coin</text>
    <!-- Doge coin -->
    <circle cx="100" cy="162" r="16" fill="#c6a827" class="spin"/>
    <text x="100" y="168" text-anchor="middle" font-size="14" font-weight="bold" fill="white">Ð</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#c6a827" font-family="sans-serif" font-weight="bold">DOGE</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 8  PEPE TRADER  – green frog with trading terminal
# ─────────────────────────────────────────────────────────────────────────────
write("char_008", '''
  <g class="float">
    <!-- body -->
    <ellipse cx="100" cy="150" rx="52" ry="44" fill="#4a9e4a"/>
    <!-- tie (meme rich) -->
    <polygon points="100,128 92,148 100,155 108,148" fill="#f7931a"/>
    <!-- neck -->
    <rect x="87" y="113" width="26" height="18" rx="4" fill="#5ab85a"/>
    <!-- frog head -->
    <ellipse cx="100" cy="86" rx="46" ry="40" fill="#5ab85a"/>
    <!-- big bulging eyes -->
    <circle cx="78" cy="70" r="18" fill="white" class="blink"/>
    <circle cx="122" cy="70" r="18" fill="white" class="blink"/>
    <circle cx="79" cy="71" r="11" fill="#1a5c1a"/>
    <circle cx="123" cy="71" r="11" fill="#1a5c1a"/>
    <circle cx="80" cy="69" r="4" fill="black"/>
    <circle cx="124" cy="69" r="4" fill="black"/>
    <circle cx="81" cy="68" r="1.5" fill="white"/>
    <circle cx="125" cy="68" r="1.5" fill="white"/>
    <!-- wide smug mouth -->
    <path d="M72 106 Q100 125 128 106 Q115 118 100 116 Q85 118 72 106Z" fill="#2a7a2a"/>
    <!-- hand holding phone with charts -->
    <rect x="130" y="100" width="38" height="28" rx="4" fill="#0d0d1a" stroke="#00ff00" stroke-width="1.5"/>
    <polyline points="134,122 140,116 146,118 152,110 158,106 164,102" stroke="#00ff00" stroke-width="1.5" fill="none" class="pulse"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#4a9e4a" font-family="sans-serif" font-weight="bold">PEPE</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 9  DIAMOND HANDS  – hodler, diamond fists
# ─────────────────────────────────────────────────────────────────────────────
write("char_009", '''
  <g class="float">
    <!-- body -->
    <rect x="60" y="128" width="80" height="62" rx="8" fill="#1a237e"/>
    <!-- HODL text on shirt -->
    <text x="100" y="162" text-anchor="middle" font-size="14" fill="#b3e5fc" font-weight="bold" font-family="monospace">HODL</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#ffd54f"/>
    <!-- head -->
    <ellipse cx="100" cy="90" rx="36" ry="38" fill="#ffd54f"/>
    <!-- hair -->
    <ellipse cx="100" cy="58" rx="34" ry="18" fill="#e65100"/>
    <!-- eyes (determined) -->
    <ellipse cx="85" cy="88" rx="8" ry="7" fill="white" class="blink"/>
    <ellipse cx="115" cy="88" rx="8" ry="7" fill="white" class="blink"/>
    <circle cx="85" cy="89" r="4" fill="#1a1a1a"/>
    <circle cx="115" cy="89" r="4" fill="#1a1a1a"/>
    <!-- fierce eyebrows -->
    <rect x="78" y="78" width="14" height="4" rx="2" fill="#e65100" transform="rotate(10,85,80)"/>
    <rect x="108" y="78" width="14" height="4" rx="2" fill="#e65100" transform="rotate(-10,115,80)"/>
    <!-- mouth (determined) -->
    <rect x="88" y="109" width="24" height="4" rx="2" fill="#c08040"/>
    <!-- diamond hands left -->
    <polygon points="28,140 36,120 44,140 36,160" fill="#b2ebf2" class="pulse"/>
    <polygon points="28,140 36,160 44,140" fill="#80deea" class="pulse"/>
    <line x1="36" y1="120" x2="36" y2="140" stroke="#4dd0e1" stroke-width="1" opacity="0.5"/>
    <!-- diamond hands right -->
    <polygon points="156,140 164,120 172,140 164,160" fill="#b2ebf2" class="pulse"/>
    <polygon points="156,140 164,160 172,140" fill="#80deea" class="pulse"/>
    <line x1="164" y1="120" x2="164" y2="140" stroke="#4dd0e1" stroke-width="1" opacity="0.5"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#b3e5fc" font-family="sans-serif" font-weight="bold">DIAMOND HANDS</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 10  CRYPTO KAREN  – FUD spreader, angry face, newspaper
# ─────────────────────────────────────────────────────────────────────────────
write("char_010", '''
  <g class="float">
    <!-- blazer -->
    <rect x="55" y="128" width="90" height="65" rx="8" fill="#9c27b0"/>
    <!-- neck -->
    <rect x="87" y="113" width="26" height="18" rx="4" fill="#ffccbc"/>
    <!-- head -->
    <ellipse cx="100" cy="90" rx="38" ry="40" fill="#ffccbc"/>
    <!-- Karen hair (signature) -->
    <path d="M62 80 Q65 50 100 52 Q135 50 138 80 Q128 58 100 60 Q72 58 62 80Z" fill="#f5f5f5"/>
    <path d="M62 80 Q58 95 62 110 Q64 95 66 80Z" fill="#f5f5f5"/>
    <path d="M138 80 Q142 95 138 110 Q136 95 134 80Z" fill="#f5f5f5"/>
    <!-- angry eyes -->
    <ellipse cx="84" cy="88" rx="8" ry="6" fill="white" class="blink"/>
    <ellipse cx="116" cy="88" rx="8" ry="6" fill="white" class="blink"/>
    <circle cx="84" cy="89" r="4" fill="#880e4f"/>
    <circle cx="116" cy="89" r="4" fill="#880e4f"/>
    <!-- angry brows -->
    <rect x="76" y="78" width="18" height="4" rx="2" fill="#6d4c41" transform="rotate(15,85,80)"/>
    <rect x="106" y="78" width="18" height="4" rx="2" fill="#6d4c41" transform="rotate(-15,115,80)"/>
    <!-- yelling mouth -->
    <path d="M86 110 Q100 105 114 110 Q108 122 100 124 Q92 122 86 110Z" fill="#880e4f"/>
    <!-- newspaper "CRYPTO SCAM" -->
    <rect x="28" y="95" width="42" height="30" rx="2" fill="white" stroke="#9c27b0" stroke-width="1.5" class="shake"/>
    <text x="49" y="106" text-anchor="middle" font-size="5" fill="red" font-weight="bold">CRYPTO</text>
    <text x="49" y="115" text-anchor="middle" font-size="5" fill="red" font-weight="bold">IS A SCAM!</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ce93d8" font-family="sans-serif" font-weight="bold">CRYPTO KAREN</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 11  NAKAMOTO BOT  – android face, circuit board, BTC eyes
# ─────────────────────────────────────────────────────────────────────────────
write("char_011", '''
  <g class="float">
    <!-- robot body -->
    <rect x="60" y="128" width="80" height="62" rx="4" fill="#263238"/>
    <!-- chest LED panel -->
    <rect x="72" y="138" width="56" height="40" rx="3" fill="#1a1a2e" stroke="#f7931a" stroke-width="1"/>
    <circle cx="85" cy="155" r="4" fill="#f7931a" class="pulse"/>
    <circle cx="100" cy="155" r="4" fill="#00e5ff" class="pulse"/>
    <circle cx="115" cy="155" r="4" fill="#69f0ae" class="pulse"/>
    <!-- antenna -->
    <rect x="97" y="40" width="6" height="18" rx="3" fill="#607d8b"/>
    <circle cx="100" cy="38" r="6" fill="#f7931a" class="pulse"/>
    <!-- robot head -->
    <rect x="62" y="58" width="76" height="72" rx="10" fill="#37474f"/>
    <!-- eye screens showing ₿ -->
    <rect x="72" y="72" width="22" height="18" rx="4" fill="#0d0d1a" stroke="#f7931a" stroke-width="1.5"/>
    <rect x="106" y="72" width="22" height="18" rx="4" fill="#0d0d1a" stroke="#f7931a" stroke-width="1.5"/>
    <text x="83" y="85" text-anchor="middle" font-size="13" fill="#f7931a" class="pulse">₿</text>
    <text x="117" y="85" text-anchor="middle" font-size="13" fill="#f7931a" class="pulse">₿</text>
    <!-- speaker mouth -->
    <rect x="78" y="104" width="44" height="14" rx="4" fill="#1a1a2e" stroke="#607d8b" stroke-width="1"/>
    <line x1="86" y1="111" x2="88" y2="108" stroke="#69f0ae" stroke-width="1.5"/>
    <line x1="93" y1="111" x2="95" y2="108" stroke="#69f0ae" stroke-width="1.5"/>
    <line x1="100" y1="111" x2="102" y2="108" stroke="#69f0ae" stroke-width="1.5"/>
    <line x1="107" y1="111" x2="109" y2="108" stroke="#69f0ae" stroke-width="1.5"/>
    <line x1="114" y1="111" x2="116" y2="108" stroke="#69f0ae" stroke-width="1.5"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f7931a" font-family="sans-serif" font-weight="bold">NAKAMOTO BOT</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 12  MOON GIRL  – astronaut, moon, BTC flag
# ─────────────────────────────────────────────────────────────────────────────
write("char_012", '''
  <g class="float">
    <!-- spacesuit body -->
    <ellipse cx="100" cy="152" rx="50" ry="42" fill="#e0e0e0"/>
    <!-- suit details -->
    <rect x="82" y="135" width="36" height="30" rx="4" fill="#bdbdbd"/>
    <rect x="88" y="140" width="12" height="8" rx="2" fill="#0d0d1a" stroke="#f7931a" stroke-width="1"/>
    <text x="94" y="147" text-anchor="middle" font-size="5" fill="#f7931a">₿</text>
    <!-- helmet -->
    <circle cx="100" cy="85" r="48" fill="#37474f" stroke="#607d8b" stroke-width="2"/>
    <circle cx="100" cy="85" r="38" fill="#0d0d1a"/>
    <!-- face inside helmet -->
    <ellipse cx="100" cy="88" rx="28" ry="30" fill="#ffccbc"/>
    <!-- eyes -->
    <circle cx="88" cy="84" r="7" fill="white" class="blink"/>
    <circle cx="112" cy="84" r="7" fill="white" class="blink"/>
    <circle cx="89" cy="85" r="4" fill="#1a1a1a"/>
    <circle cx="113" cy="85" r="4" fill="#1a1a1a"/>
    <circle cx="90" cy="83" r="1.5" fill="white"/>
    <circle cx="114" cy="83" r="1.5" fill="white"/>
    <!-- smile -->
    <path d="M90 104 Q100 114 110 104" stroke="#c08060" stroke-width="2.5" fill="none"/>
    <!-- BTC flag -->
    <line x1="158" y1="40" x2="158" y2="80" stroke="#aaa" stroke-width="2"/>
    <rect x="158" y="40" width="26" height="18" rx="2" fill="#f7931a" class="pulse"/>
    <text x="171" y="53" text-anchor="middle" font-size="12" font-weight="bold" fill="white">₿</text>
    <!-- moon in background -->
    <circle cx="35" cy="45" r="22" fill="#fff9c4" opacity="0.7"/>
    <circle cx="30" cy="40" r="6" fill="#f0e68c" opacity="0.5"/>
    <circle cx="42" cy="52" r="4" fill="#f0e68c" opacity="0.5"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#e0e0e0" font-family="sans-serif" font-weight="bold">MOON GIRL</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 13  WHALE  – big whale, drowning alts
# ─────────────────────────────────────────────────────────────────────────────
write("char_013", '''
  <g class="float">
    <!-- ocean -->
    <rect x="0" y="140" width="200" height="60" rx="0" fill="#0d47a1" opacity="0.6"/>
    <!-- whale body -->
    <ellipse cx="100" cy="125" rx="80" ry="55" fill="#1565c0"/>
    <!-- belly -->
    <ellipse cx="100" cy="140" rx="55" ry="30" fill="#e3f2fd" opacity="0.5"/>
    <!-- tail -->
    <path d="M20 120 Q5 100 15 85 Q25 100 20 120Z" fill="#0d47a1"/>
    <path d="M20 130 Q5 150 15 165 Q25 148 20 130Z" fill="#0d47a1"/>
    <!-- head -->
    <ellipse cx="155" cy="105" rx="40" ry="35" fill="#1976d2"/>
    <!-- smile -->
    <path d="M140 118 Q155 130 170 118" stroke="#e3f2fd" stroke-width="3" fill="none"/>
    <!-- eye -->
    <circle cx="165" cy="98" r="9" fill="white" class="blink"/>
    <circle cx="166" cy="99" r="5" fill="#0d47a1"/>
    <circle cx="167" cy="97" r="2" fill="white"/>
    <!-- spout BTC -->
    <path d="M145 72 Q148 45 152 35 Q150 50 155 60 Q158 48 160 35 Q163 50 158 72Z" fill="#4fc3f7" class="pulse"/>
    <circle cx="150" cy="28" r="8" fill="#f7931a" class="pulse"/>
    <text x="150" y="33" text-anchor="middle" font-size="8" font-weight="bold" fill="white">₿</text>
    <!-- dollar signs in water -->
    <text x="30" y="170" font-size="14" fill="#f7931a" opacity="0.8" class="pulse">$</text>
    <text x="80" y="178" font-size="10" fill="#f7931a" opacity="0.6" class="pulse">$</text>
    <text x="140" y="172" font-size="12" fill="#f7931a" opacity="0.7" class="pulse">$</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#4fc3f7" font-family="sans-serif" font-weight="bold">CRYPTO WHALE</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 14  LASER EYES PRESIDENT  – generic political figure w/ laser eyes
# ─────────────────────────────────────────────────────────────────────────────
write("char_014", '''
  <g class="float">
    <!-- suit -->
    <rect x="55" y="130" width="90" height="65" rx="8" fill="#1a237e"/>
    <polygon points="100,128 90,155 100,158 110,155" fill="#b71c1c"/>
    <rect x="94" y="128" width="12" height="26" fill="white"/>
    <!-- american flag pin -->
    <rect x="64" y="138" width="10" height="7" rx="1" fill="#002868"/>
    <rect x="64" y="140" width="10" height="2.5" fill="white"/>
    <rect x="64" y="143" width="10" height="2" fill="#bf0a30"/>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="20" rx="4" fill="#c8956c"/>
    <!-- head -->
    <ellipse cx="100" cy="90" rx="37" ry="40" fill="#c8956c"/>
    <!-- grey hair -->
    <path d="M63 80 Q66 52 100 55 Q134 52 137 80 Q122 62 100 64 Q78 62 63 80Z" fill="#9e9e9e"/>
    <!-- laser eyes glowing -->
    <ellipse cx="84" cy="88" rx="9" ry="7" fill="white"/>
    <ellipse cx="116" cy="88" rx="9" ry="7" fill="white"/>
    <ellipse cx="84" cy="89" rx="6" ry="5" fill="#ff0000" class="laser"/>
    <ellipse cx="116" cy="89" rx="6" ry="5" fill="#ff0000" class="laser"/>
    <line x1="75" y1="89" x2="0" y2="95" stroke="#ff2200" stroke-width="2.5" opacity="0.9" class="laser"/>
    <line x1="125" y1="89" x2="200" y2="95" stroke="#ff2200" stroke-width="2.5" opacity="0.9" class="laser"/>
    <!-- mouth (determined) -->
    <rect x="88" y="109" width="24" height="4" rx="2" fill="#a06040"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ef9a9a" font-family="sans-serif" font-weight="bold">LASER PRESIDENT</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 15  CRYPTO BRO  – sunglasses, lamborghini keys, ape
# ─────────────────────────────────────────────────────────────────────────────
write("char_015", '''
  <g class="float">
    <!-- hoodie -->
    <path d="M55 200 Q60 130 100 125 Q140 130 145 200Z" fill="#6a1b9a"/>
    <!-- hood up -->
    <path d="M55 128 Q60 105 100 110 Q140 105 145 128 Q125 118 100 120 Q75 118 55 128Z" fill="#7b1fa2"/>
    <!-- neck -->
    <rect x="88" y="110" width="24" height="18" rx="4" fill="#cc9966"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#cc9966"/>
    <!-- sunglasses (reflective gold) -->
    <rect x="70" y="81" width="24" height="14" rx="6" fill="#f9a825" opacity="0.9"/>
    <rect x="106" y="81" width="24" height="14" rx="6" fill="#f9a825" opacity="0.9"/>
    <line x1="94" y1="88" x2="106" y2="88" stroke="#e65100" stroke-width="2"/>
    <!-- reflection in glasses -->
    <ellipse cx="80" cy="87" rx="7" ry="5" fill="#fff9c4" opacity="0.4"/>
    <ellipse cx="118" cy="87" rx="7" ry="5" fill="#fff9c4" opacity="0.4"/>
    <!-- smug grin -->
    <path d="M86 110 Q100 122 114 110 Q107 118 100 116 Q93 118 86 110Z" fill="#aa7040"/>
    <!-- Lambo key fob -->
    <rect x="148" y="80" width="22" height="14" rx="4" fill="#f9a825" stroke="#e65100" stroke-width="1.5" class="pulse"/>
    <text x="159" y="91" text-anchor="middle" font-size="9" fill="#e65100" font-weight="bold">🔑</text>
    <!-- ape NFT holder badge -->
    <circle cx="36" cy="50" r="18" fill="#1a237e" stroke="#f9a825" stroke-width="2" class="pulse"/>
    <text x="36" y="56" text-anchor="middle" font-size="16">🦍</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ce93d8" font-family="sans-serif" font-weight="bold">CRYPTO BRO</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 16  HAL FINNEY  – the legend, first BTC receiver
# ─────────────────────────────────────────────────────────────────────────────
write("char_016", '''
  <g class="float">
    <!-- shirt -->
    <rect x="58" y="128" width="84" height="65" rx="8" fill="#0d47a1"/>
    <!-- BTC genesis block on shirt -->
    <rect x="74" y="138" width="52" height="32" rx="3" fill="#0a3060" stroke="#f7931a" stroke-width="1"/>
    <text x="100" y="150" text-anchor="middle" font-size="5" fill="#f7931a" font-family="monospace">Block #170</text>
    <text x="100" y="159" text-anchor="middle" font-size="5" fill="#90caf9" font-family="monospace">First TX</text>
    <text x="100" y="167" text-anchor="middle" font-size="5" fill="#90caf9" font-family="monospace">Jan 12 2009</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f5cba7"/>
    <!-- head (kind face) -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#f5cba7"/>
    <!-- glasses -->
    <rect x="74" y="82" width="20" height="14" rx="6" fill="none" stroke="#555" stroke-width="2.5"/>
    <rect x="106" y="82" width="20" height="14" rx="6" fill="none" stroke="#555" stroke-width="2.5"/>
    <line x1="94" y1="89" x2="106" y2="89" stroke="#555" stroke-width="2"/>
    <!-- warm smile -->
    <path d="M86 110 Q100 122 114 110" stroke="#c08060" stroke-width="2.5" fill="none"/>
    <!-- grey hair -->
    <path d="M64 82 Q68 56 100 58 Q132 56 136 82 Q120 66 100 68 Q80 66 64 82Z" fill="#9e9e9e"/>
    <!-- halo (legend status) -->
    <ellipse cx="100" cy="46" rx="26" ry="8" fill="none" stroke="#f7931a" stroke-width="2.5" opacity="0.7" class="pulse"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#90caf9" font-family="sans-serif" font-weight="bold">HAL FINNEY</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 17  ROSS ULBRICHT  – silk road, free ross symbol
# ─────────────────────────────────────────────────────────────────────────────
write("char_017", '''
  <g class="float">
    <!-- shirt -->
    <rect x="60" y="128" width="80" height="65" rx="8" fill="#1b5e20"/>
    <!-- FREE ROSS text -->
    <text x="100" y="150" text-anchor="middle" font-size="9" fill="#a5d6a7" font-weight="bold">FREE</text>
    <text x="100" y="163" text-anchor="middle" font-size="9" fill="#a5d6a7" font-weight="bold">ROSS</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f0c080"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#f0c080"/>
    <!-- dark beard -->
    <path d="M68 108 Q100 130 132 108 Q120 125 100 128 Q80 125 68 108Z" fill="#3e2723"/>
    <!-- dark wavy hair -->
    <path d="M64 75 Q68 48 100 50 Q132 48 136 75 Q122 58 100 60 Q78 58 64 75Z" fill="#3e2723"/>
    <!-- kind deep-set eyes -->
    <ellipse cx="84" cy="84" rx="8" ry="7" fill="white" class="blink"/>
    <ellipse cx="116" cy="84" rx="8" ry="7" fill="white" class="blink"/>
    <circle cx="84" cy="85" r="4.5" fill="#2a1a0a"/>
    <circle cx="116" cy="85" r="4.5" fill="#2a1a0a"/>
    <!-- silk road silkworm icon -->
    <circle cx="160" cy="40" r="18" fill="#1b5e20" stroke="#a5d6a7" stroke-width="1.5" class="pulse"/>
    <text x="160" y="46" text-anchor="middle" font-size="14">🐛</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#a5d6a7" font-family="sans-serif" font-weight="bold">SILK ROAD</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 18  WARREN BUFFETT  – old school anti-Bitcoin, cherry coke
# ─────────────────────────────────────────────────────────────────────────────
write("char_018", '''
  <g class="float">
    <!-- old-school suit -->
    <rect x="55" y="130" width="90" height="65" rx="8" fill="#4a2c0a"/>
    <polygon points="100,128 90,155 100,158 110,155" fill="#b71c1c"/>
    <rect x="94" y="128" width="12" height="26" fill="white"/>
    <!-- neck -->
    <rect x="87" y="113" width="26" height="20" rx="4" fill="#f5cba7"/>
    <!-- head (elderly) -->
    <ellipse cx="100" cy="91" rx="37" ry="39" fill="#f5cba7"/>
    <!-- wrinkles -->
    <path d="M72 96 Q80 92 88 96" stroke="#d4a070" stroke-width="1.5" fill="none"/>
    <path d="M112 96 Q120 92 128 96" stroke="#d4a070" stroke-width="1.5" fill="none"/>
    <path d="M82 110 Q100 115 118 110" stroke="#d4a070" stroke-width="1" fill="none"/>
    <!-- thick glasses -->
    <rect x="72" y="82" width="22" height="16" rx="8" fill="none" stroke="#1a1a1a" stroke-width="3"/>
    <rect x="106" y="82" width="22" height="16" rx="8" fill="none" stroke="#1a1a1a" stroke-width="3"/>
    <line x1="94" y1="90" x2="106" y2="90" stroke="#1a1a1a" stroke-width="2"/>
    <!-- eyes -->
    <circle cx="83" cy="90" r="6" fill="white" class="blink"/>
    <circle cx="117" cy="90" r="6" fill="white" class="blink"/>
    <circle cx="83" cy="90" r="3" fill="#634820"/>
    <circle cx="117" cy="90" r="3" fill="#634820"/>
    <!-- white hair (wispy) -->
    <path d="M63 84 Q66 58 100 60 Q134 58 137 84 Q126 68 100 70 Q74 68 63 84Z" fill="#f5f5f5"/>
    <!-- cherry coke can -->
    <rect x="28" y="85" width="22" height="36" rx="6" fill="#b71c1c"/>
    <rect x="28" y="85" width="22" height="12" rx="4" fill="#e53935"/>
    <text x="39" y="116" text-anchor="middle" font-size="4" fill="white" font-weight="bold">CHERRY</text>
    <!-- X through Bitcoin symbol -->
    <circle cx="158" cy="42" r="18" fill="#0d0d1a" stroke="#b71c1c" stroke-width="2"/>
    <text x="158" y="48" text-anchor="middle" font-size="15" fill="#555">₿</text>
    <line x1="144" y1="28" x2="172" y2="56" stroke="#b71c1c" stroke-width="3"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ffcc80" font-family="sans-serif" font-weight="bold">WARREN B.</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 19  CZ (CHANGPENG ZHAO)  – Binance, BNB logo, t-shirt
# ─────────────────────────────────────────────────────────────────────────────
write("char_019", '''
  <g class="float">
    <!-- yellow tshirt -->
    <rect x="60" y="128" width="80" height="65" rx="8" fill="#f3ba2f"/>
    <!-- BNB on shirt -->
    <polygon points="100,137 107,148 100,152 93,148" fill="white" class="pulse"/>
    <polygon points="100,148 107,148 110,155 100,160 90,155 93,148" fill="#d4922a" class="pulse"/>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f5d090"/>
    <!-- Asian features, friendly face -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#f5d090"/>
    <!-- black hair -->
    <ellipse cx="100" cy="58" rx="36" ry="18" fill="#1a1a1a"/>
    <!-- eyes (slightly almond, happy) -->
    <path d="M76 88 Q84 82 92 88 Q84 86 76 88Z" fill="#1a1a1a" class="blink"/>
    <path d="M108 88 Q116 82 124 88 Q116 86 108 88Z" fill="#1a1a1a" class="blink"/>
    <ellipse cx="84" cy="87" rx="5" ry="4" fill="white" class="blink"/>
    <ellipse cx="116" cy="87" rx="5" ry="4" fill="white" class="blink"/>
    <circle cx="84" cy="87" r="3" fill="#1a1a1a"/>
    <circle cx="116" cy="87" r="3" fill="#1a1a1a"/>
    <!-- big smile -->
    <path d="M82 110 Q100 126 118 110 Q108 120 100 118 Q92 120 82 110Z" fill="#c08040"/>
    <!-- BNB spinning coin above -->
    <circle cx="155" cy="38" r="20" fill="#f3ba2f" stroke="#d4922a" stroke-width="2" class="spin"/>
    <text x="155" y="44" text-anchor="middle" font-size="14" font-weight="bold" fill="white">BNB</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f3ba2f" font-family="sans-serif" font-weight="bold">CZ</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 20  PETER SCHIFF  – gold bug, hates Bitcoin, gold bars
# ─────────────────────────────────────────────────────────────────────────────
write("char_020", '''
  <g class="float">
    <!-- suit -->
    <rect x="55" y="130" width="90" height="65" rx="8" fill="#5d4037"/>
    <polygon points="100,128 90,155 100,158 110,155" fill="#b8860b"/>
    <rect x="94" y="128" width="12" height="26" fill="#fffde7"/>
    <!-- neck -->
    <rect x="87" y="113" width="26" height="20" rx="4" fill="#e8b090"/>
    <!-- head -->
    <ellipse cx="100" cy="91" rx="38" ry="40" fill="#e8b090"/>
    <!-- grey hair (balding) -->
    <path d="M62 82 Q66 58 100 60 Q134 58 138 82 Q125 66 100 68 Q75 66 62 82Z" fill="#9e9e9e"/>
    <!-- annoyed frown -->
    <path d="M84 115 Q100 108 116 115" stroke="#c08060" stroke-width="3" fill="none"/>
    <path d="M84 115 Q100 110 116 115" stroke="#c08060" stroke-width="2" fill="none"/>
    <!-- eyes -->
    <ellipse cx="84" cy="88" rx="8" ry="6" fill="white" class="blink"/>
    <ellipse cx="116" cy="88" rx="8" ry="6" fill="white" class="blink"/>
    <circle cx="84" cy="88" r="4" fill="#2a1a0a"/>
    <circle cx="116" cy="88" r="4" fill="#2a1a0a"/>
    <!-- gold bars he loves -->
    <rect x="24" y="88" width="30" height="20" rx="2" fill="#fdd835" stroke="#f9a825" stroke-width="1.5" class="pulse"/>
    <rect x="24" y="110" width="30" height="20" rx="2" fill="#fdd835" stroke="#f9a825" stroke-width="1.5" class="pulse"/>
    <text x="39" y="101" text-anchor="middle" font-size="7" fill="#5d4037" font-weight="bold">GOLD</text>
    <text x="39" y="123" text-anchor="middle" font-size="7" fill="#5d4037" font-weight="bold">GOLD</text>
    <!-- X through BTC -->
    <circle cx="158" cy="42" r="16" fill="#0d0d1a" stroke="#fdd835" stroke-width="1.5"/>
    <text x="158" y="47" text-anchor="middle" font-size="13" fill="#555">₿</text>
    <line x1="146" y1="30" x2="170" y2="54" stroke="#fdd835" stroke-width="2.5"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#fdd835" font-family="sans-serif" font-weight="bold">PETER SCHIFF</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 21  SOLANA SAM (FTX SAM)  – curly hair, SBF
# ─────────────────────────────────────────────────────────────────────────────
write("char_021", '''
  <g class="float">
    <!-- casual FTX tshirt -->
    <rect x="60" y="128" width="80" height="65" rx="8" fill="#0e1f40"/>
    <!-- FTX logo area -->
    <text x="100" y="158" text-anchor="middle" font-size="11" fill="#9945ff" font-weight="bold" class="pulse">FTX</text>
    <text x="100" y="170" text-anchor="middle" font-size="8" fill="#ef4444">BANKRUPT</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f0c080"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#f0c080"/>
    <!-- extremely curly hair -->
    <circle cx="80" cy="60" r="14" fill="#3e2723"/>
    <circle cx="92" cy="52" r="14" fill="#3e2723"/>
    <circle cx="108" cy="52" r="14" fill="#3e2723"/>
    <circle cx="120" cy="60" r="14" fill="#3e2723"/>
    <circle cx="100" cy="56" r="12" fill="#3e2723"/>
    <circle cx="72" cy="72" r="10" fill="#3e2723"/>
    <circle cx="128" cy="72" r="10" fill="#3e2723"/>
    <!-- tired eyes -->
    <ellipse cx="84" cy="87" rx="8" ry="6" fill="white" class="blink"/>
    <ellipse cx="116" cy="87" rx="8" ry="6" fill="white" class="blink"/>
    <circle cx="84" cy="87" r="4" fill="#2a1a0a"/>
    <circle cx="116" cy="87" r="4" fill="#2a1a0a"/>
    <!-- apologetic mouth -->
    <path d="M86 112 Q100 107 114 112" stroke="#c08060" stroke-width="2.5" fill="none"/>
    <!-- money going down chart -->
    <rect x="140" y="75" width="42" height="30" rx="4" fill="#0d0d1a" stroke="#ef4444" stroke-width="1.5"/>
    <polyline points="144,80 150,83 156,82 162,90 168,94 178,100" stroke="#ef4444" stroke-width="2" fill="none" class="pulse"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#9945ff" font-family="sans-serif" font-weight="bold">SBF</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 22  CRYPTO WIZARD  – purple robes, magic spell = BTC
# ─────────────────────────────────────────────────────────────────────────────
write("char_022", '''
  <g class="float">
    <!-- robe -->
    <path d="M45 200 Q55 140 100 128 Q145 140 155 200Z" fill="#4a148c"/>
    <!-- star pattern on robe -->
    <text x="75" y="165" font-size="12" fill="#ce93d8" opacity="0.6">✦</text>
    <text x="115" y="155" font-size="10" fill="#ce93d8" opacity="0.5">✦</text>
    <text x="95" y="175" font-size="8" fill="#ce93d8" opacity="0.4">✦</text>
    <!-- wizard hat -->
    <path d="M62 78 Q100 10 138 78 Q122 70 100 72 Q78 70 62 78Z" fill="#6a1b9a"/>
    <rect x="58" y="75" width="84" height="12" rx="4" fill="#7b1fa2"/>
    <!-- hat star -->
    <text x="100" y="45" text-anchor="middle" font-size="20" fill="#f7931a" class="spin">★</text>
    <!-- face -->
    <ellipse cx="100" cy="100" rx="36" ry="34" fill="#e8c090"/>
    <!-- long beard -->
    <path d="M74 120 Q100 160 126 120 Q118 145 100 152 Q82 145 74 120Z" fill="#e0e0e0"/>
    <!-- eyes -->
    <ellipse cx="84" cy="94" rx="8" ry="7" fill="white" class="blink"/>
    <ellipse cx="116" cy="94" rx="8" ry="7" fill="white" class="blink"/>
    <circle cx="84" cy="95" r="4" fill="#4a148c"/>
    <circle cx="116" cy="95" r="4" fill="#4a148c"/>
    <!-- magic BTC orb in hand -->
    <circle cx="152" cy="130" r="20" fill="rgba(247,147,26,0.2)" stroke="#f7931a" stroke-width="2" class="pulse"/>
    <circle cx="152" cy="130" r="12" fill="#f7931a" class="pulse"/>
    <text x="152" y="136" text-anchor="middle" font-size="14" font-weight="bold" fill="white">₿</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ce93d8" font-family="sans-serif" font-weight="bold">CRYPTO WIZARD</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 23  METAVERSE META  – AR headset, virtual world
# ─────────────────────────────────────────────────────────────────────────────
write("char_023", '''
  <g class="float">
    <!-- body -->
    <rect x="60" y="128" width="80" height="65" rx="8" fill="#0050d0"/>
    <!-- meta logo -->
    <text x="100" y="162" text-anchor="middle" font-size="20" fill="#00bfff" class="pulse">∞</text>
    <!-- VR headset -->
    <rect x="56" y="68" width="88" height="48" rx="18" fill="#37474f" stroke="#0050d0" stroke-width="2"/>
    <!-- visor glass -->
    <rect x="62" y="76" width="34" height="28" rx="10" fill="#4fc3f7" opacity="0.8"/>
    <rect x="104" y="76" width="34" height="28" rx="10" fill="#4fc3f7" opacity="0.8"/>
    <!-- pixel grid in visor -->
    <line x1="66" y1="80" x2="92" y2="80" stroke="white" stroke-width="0.5" opacity="0.4"/>
    <line x1="66" y1="86" x2="92" y2="86" stroke="white" stroke-width="0.5" opacity="0.4"/>
    <line x1="66" y1="92" x2="92" y2="92" stroke="white" stroke-width="0.5" opacity="0.4"/>
    <line x1="66" y1="98" x2="92" y2="98" stroke="white" stroke-width="0.5" opacity="0.4"/>
    <!-- NFT art floating -->
    <rect x="28" y="40" width="30" height="30" rx="4" fill="#311b92" stroke="#7c4dff" stroke-width="1.5" class="float"/>
    <text x="43" y="60" text-anchor="middle" font-size="18">🦧</text>
    <!-- body below headset -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#e0e0e0"/>
    <!-- floating BTC in metaverse -->
    <circle cx="162" cy="42" r="16" fill="#f7931a" opacity="0.9" class="pulse"/>
    <text x="162" y="48" text-anchor="middle" font-size="14" font-weight="bold" fill="white">₿</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#4fc3f7" font-family="sans-serif" font-weight="bold">META BRO</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 24  BITCOIN MAXI  – no-coiner hater, orange pilled, intense
# ─────────────────────────────────────────────────────────────────────────────
write("char_024", '''
  <g class="float">
    <!-- orange tshirt -->
    <rect x="60" y="128" width="80" height="65" rx="8" fill="#e65100"/>
    <!-- text on shirt -->
    <text x="100" y="150" text-anchor="middle" font-size="8" fill="white" font-weight="bold">BITCOIN</text>
    <text x="100" y="162" text-anchor="middle" font-size="8" fill="white" font-weight="bold">OR</text>
    <text x="100" y="174" text-anchor="middle" font-size="8" fill="white" font-weight="bold">NOTHING</text>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="18" rx="4" fill="#f5cba7"/>
    <!-- head -->
    <ellipse cx="100" cy="88" rx="36" ry="38" fill="#f5cba7"/>
    <!-- spiky intense hair -->
    <path d="M68 74 Q65 52 72 45 Q76 60 74 74Z" fill="#1a1a1a"/>
    <path d="M80 66 Q82 44 88 40 Q90 56 86 68Z" fill="#1a1a1a"/>
    <path d="M96 62 Q100 40 104 62 Q100 56 96 62Z" fill="#1a1a1a"/>
    <path d="M112 66 Q118 44 120 68 Q114 58 112 66Z" fill="#1a1a1a"/>
    <path d="M124 74 Q128 52 132 45 Q128 60 126 74Z" fill="#1a1a1a"/>
    <!-- intense eyes -->
    <ellipse cx="84" cy="88" rx="9" ry="8" fill="white" class="blink"/>
    <ellipse cx="116" cy="88" rx="9" ry="8" fill="white" class="blink"/>
    <circle cx="84" cy="89" r="5" fill="#e65100"/>
    <circle cx="116" cy="89" r="5" fill="#e65100"/>
    <circle cx="85" cy="87" r="2" fill="white"/>
    <circle cx="117" cy="87" r="2" fill="white"/>
    <!-- Bitcoin halo -->
    <circle cx="100" cy="42" r="24" fill="none" stroke="#f7931a" stroke-width="3" stroke-dasharray="8 4" class="spin"/>
    <text x="100" y="47" text-anchor="middle" font-size="14" fill="#f7931a" font-weight="bold" class="pulse">₿</text>
    <!-- shouting mouth -->
    <path d="M84 114 Q100 108 116 114 Q108 122 100 124 Q92 122 84 114Z" fill="#e65100"/>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#ffcc80" font-family="sans-serif" font-weight="bold">BITCOIN MAXI</text>
  </g>
''')

# ─────────────────────────────────────────────────────────────────────────────
# 25  CRYPTO PRINCESS  – crown, feminine, sparkles, ETH+BTC
# ─────────────────────────────────────────────────────────────────────────────
write("char_025", '''
  <g class="float">
    <!-- gown -->
    <path d="M40 200 Q55 140 100 130 Q145 140 160 200Z" fill="#880e4f"/>
    <!-- gown sparkles -->
    <text x="65" y="165" font-size="12" fill="#f48fb1" opacity="0.6">✦</text>
    <text x="130" y="155" font-size="10" fill="#f48fb1" opacity="0.5">✦</text>
    <text x="100" y="178" font-size="8" fill="#f48fb1" opacity="0.4">✦</text>
    <!-- crown -->
    <path d="M68 66 L72 46 L82 58 L100 44 L118 58 L128 46 L132 66Z" fill="#f9a825"/>
    <rect x="68" y="62" width="64" height="12" rx="2" fill="#f9a825"/>
    <!-- crown jewels -->
    <circle cx="82" cy="58" r="5" fill="#e53935" class="pulse"/>
    <circle cx="100" cy="48" r="5" fill="#f7931a" class="pulse"/>
    <circle cx="118" cy="58" r="5" fill="#1e88e5" class="pulse"/>
    <!-- neck -->
    <rect x="88" y="113" width="24" height="20" rx="4" fill="#fce4ec"/>
    <!-- face -->
    <ellipse cx="100" cy="93" rx="38" ry="40" fill="#fce4ec"/>
    <!-- flowing hair -->
    <path d="M62 85 Q60 130 68 145 Q64 120 66 90Z" fill="#f06292"/>
    <path d="M138 85 Q140 130 132 145 Q136 120 134 90Z" fill="#f06292"/>
    <ellipse cx="100" cy="68" rx="38" ry="20" fill="#f06292"/>
    <!-- sparkly eyes -->
    <ellipse cx="85" cy="92" rx="9" ry="8" fill="white" class="blink"/>
    <ellipse cx="115" cy="92" rx="9" ry="8" fill="white" class="blink"/>
    <circle cx="85" cy="93" r="5" fill="#880e4f"/>
    <circle cx="115" cy="93" r="5" fill="#880e4f"/>
    <circle cx="83" cy="90" r="2" fill="white"/>
    <circle cx="113" cy="90" r="2" fill="white"/>
    <!-- smile -->
    <path d="M87 114 Q100 126 113 114" stroke="#e91e8c" stroke-width="2.5" fill="none"/>
    <!-- ETH + BTC mini coins -->
    <circle cx="155" cy="40" r="12" fill="#627eea" class="pulse"/>
    <text x="155" y="45" text-anchor="middle" font-size="10" fill="white">◆</text>
    <circle cx="175" cy="55" r="12" fill="#f7931a" class="pulse"/>
    <text x="175" y="60" text-anchor="middle" font-size="10" fill="white">₿</text>
    <text x="100" y="192" text-anchor="middle" font-size="11" fill="#f48fb1" font-family="sans-serif" font-weight="bold">CRYPTO PRINCESS</text>
  </g>
''')

print(f"\n✅ Generated 25 animated SVG avatars in {OUT}")
