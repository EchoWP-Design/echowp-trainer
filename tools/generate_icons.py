"""Erzeugt App-Symbole für EchoWP Trainer aus dem runden Elefanten-Logo.

Maße wie bei allen EchoWP-App-Symbolen (Angleichung 17.12.2026): Elefant aus Entwurf 01,
im 1024er-Kreis scale 2.55 um (142, 140), Strich 26/18, Auge r 13; Zeichen (Kettlebell) am Punkt (234, 222).
Android-Vordergrund und maskierbares Web-Symbol: 82 % davon (Sicherheitszone).

Aufruf: python tools/generate_icons.py trainer/static/icons app/assets/icon
        node tools/render_icons.js trainer/static/icons pruefbild.png app/assets/icon  (PNG-Export, braucht Playwright)"""
import sys
from pathlib import Path

web = Path(sys.argv[1])
app = Path(sys.argv[2]) if len(sys.argv) > 2 else None
Y, K = "#FFD400", "#0A0A0A"


def elefant(c: str) -> str:
    return (f'<g fill="none" stroke="{c}" stroke-width="26" stroke-linecap="round" stroke-linejoin="round">'
            '<path d="M104 62 C 60 34, 18 80, 34 130 C 44 160, 74 170, 98 150"/>'
            '<path d="M104 62 C 132 40, 176 50, 182 92 C 186 120, 172 140, 160 160 C 150 178, 156 198, 176 196 C 192 194, 198 178, 194 164"/>'
            f'<path d="M216 180 A 32 32 0 0 0 220 138" stroke-width="18"/></g><circle cx="150" cy="90" r="13" fill="{c}"/>')


def kettlebell(c: str, rand: bool) -> str:
    """Kettlebell (Schwerpunkt Functional Fitness); `rand` = schwarzer Abstand zum Elefanten."""
    henkel = 'M214 228 C 206 196, 256 196, 248 228'
    koerper = 'M209 236 a22 20 0 0 1 44 0 c0 9 -4 14 -8 16 h-28 c-4 -2 -8 -7 -8 -16z'
    s = '<g transform="translate(234 222) scale(1.35) translate(-231 -226)">'
    if rand:
        s += f'<path d="{henkel}" fill="none" stroke="{K}" stroke-width="18" stroke-linecap="round"/>'
        s += f'<path d="{koerper}" fill="{c}" stroke="{K}" stroke-width="10" stroke-linejoin="round" paint-order="stroke"/>'
    else:
        s += f'<path d="{koerper}" fill="{c}"/>'
    return s + f'<path d="{henkel}" fill="none" stroke="{c}" stroke-width="8" stroke-linecap="round"/></g>'


def motiv(c: str = Y, rand: bool = True, faktor: float = 1.0) -> str:
    return (f'<g transform="translate(512 512) scale({2.55 * faktor:.4f}) translate(-142 -140)">'
            + elefant(c) + kettlebell(c, rand) + '</g>')


def svg(inhalt: str, back: str = '') -> str:
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">{back}{inhalt}</svg>'


KREIS = f'<circle cx="512" cy="512" r="512" fill="{K}"/>'
web.mkdir(parents=True, exist_ok=True)
(web / "app-icon.svg").write_text(svg(motiv(), KREIS))                                          # rund, Browser/Desktop
(web / "app-icon-maskable.svg").write_text(svg(motiv(faktor=0.82), f'<rect width="1024" height="1024" fill="{K}"/>'))  # Android-Sicherheitszone
if app:
    app.mkdir(parents=True, exist_ok=True)
    (app / "icon.svg").write_text(svg(motiv(), KREIS))                         # Hauptsymbol rund
    (app / "icon_foreground.svg").write_text(svg(motiv(faktor=0.82)))          # adaptiver Vordergrund
    (app / "icon_monochrome.svg").write_text(svg(motiv("#FFFFFF", False, 0.82)))  # Android 13+ Themensymbol
print("ok")
