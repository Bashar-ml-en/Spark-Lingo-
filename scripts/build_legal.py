#!/usr/bin/env python3
"""Generate the public legal pages in legal/ from one source of truth.

Every statement here must describe behaviour that ships today. When a feature
changes (accounts, sync, payments, AI), update this file in the same change.
tests/honesty.test.mjs scans the output for claims about features that do not exist.

Run: python3 scripts/build_legal.py
"""
import html
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTACT = "abulithbisha@gmail.com"
EFFECTIVE = "29 November 2026"
VERSION = "2.0"

STYLE = """
:root{--bg:#f3f5f8;--card:#fff;--ink:#171b2e;--ink2:#4b5168;--line:#dce1e9;--brand:#2f55c4}
@media (prefers-color-scheme:dark){:root{--bg:#0f1220;--card:#181c2c;--ink:#eef1f8;--ink2:#b9c0d4;--line:#2a3047;--brand:#6581d3}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.65 system-ui,-apple-system,'Segoe UI',Roboto,sans-serif}
main{max-width:720px;margin:0 auto;padding:28px 18px 60px}
a{color:var(--brand)}h1{font-size:1.9rem;line-height:1.2;margin:8px 0 4px}h2{font-size:1.15rem;margin:28px 0 6px}
.meta{color:var(--ink2);font-size:.9rem;margin:0 0 20px}.card{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:6px 20px 14px}
table{width:100%;border-collapse:collapse;font-size:.95rem}th,td{text-align:left;vertical-align:top;padding:8px 6px;border-bottom:1px solid var(--line)}
nav{display:flex;flex-wrap:wrap;gap:6px 16px;font-size:.9rem;margin-top:28px;color:var(--ink2)}
.back{font-weight:700;text-decoration:none}
"""

NAV = [
    ("privacy.html", "Privacy"),
    ("terms.html", "Terms"),
    ("voice-notice.html", "Voice & speech"),
    ("data-export.html", "Your data"),
    ("account-deletion.html", "Deleting your data"),
    ("credits.html", "Credits & licences"),
]


def page(filename, title, subtitle, body):
    nav = "".join(f'<a href="{f}">{html.escape(t)}</a>' for f, t in NAV if f != filename)
    doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)} · Spark Lingo</title>
<meta name="description" content="{html.escape(subtitle)}">
<style>{STYLE}</style>
</head>
<body>
<main>
<a class="back" href="../">← Back to Spark Lingo</a>
<h1>{html.escape(title)}</h1>
<p class="meta">{html.escape(subtitle)} · Effective {EFFECTIVE} · Version {VERSION}</p>
<div class="card">
{body}
</div>
<nav aria-label="Other legal pages">{nav}</nav>
<p class="meta">Questions: <a href="mailto:{CONTACT}">{CONTACT}</a></p>
</main>
</body>
</html>
"""
    with open(os.path.join(ROOT, "legal", filename), "w", encoding="utf-8") as f:
        f.write(doc)
    print("wrote legal/" + filename)


PRIVACY = f"""
<h2>The short version</h2>
<p>Spark Lingo has no accounts, no analytics, no advertising and no tracking. Your progress is stored on your device and is never sent to us. We cannot see who you are or how you use the app.</p>

<h2>What is stored, and where</h2>
<table>
<tr><th>Data</th><th>Where it lives</th><th>Why</th></tr>
<tr><td>Chosen language, daily goal, theme, speech speed and other settings</td><td>Your device only (browser storage or the Android app's storage)</td><td>To remember your preferences</td></tr>
<tr><td>Lesson progress, review schedule for each sentence, XP per day</td><td>Your device only</td><td>Spaced-repetition scheduling, streaks and progress screens</td></tr>
<tr><td>Sentences you flag with "Report a problem"</td><td>Your device only (included in backups you export)</td><td>So you can send them to us if you choose</td></tr>
</table>
<p>We do not receive any of this. If you clear the app's storage or uninstall the app, it is gone unless you exported a backup.</p>

<h2>What happens on the network</h2>
<ul>
<li><strong>Loading the website.</strong> When you open Spark Lingo in a browser, your browser downloads the app and course files from our hosting provider (Vercel). Like any web server, the host processes your IP address and browser details to deliver the files and protect the service, and keeps short-lived server logs. We do not use these logs to identify or profile you.</li>
<li><strong>The Android app</strong> ships with the app and courses inside it and works without a connection.</li>
<li><strong>Fonts</strong> are served from our own files. We do not load fonts, scripts or images from third parties.</li>
<li><strong>Links you tap</strong>, such as "View on Tatoeba", open another website, whose own privacy policy applies.</li>
</ul>

<h2>Voice and speech</h2>
<p>Audio is read aloud by the voices built into your device or browser. Spark Lingo prefers voices that run on your device. If a language only has an online voice in your browser, the browser vendor generates the audio and receives the text of the sentence. Optional speaking practice is off by default. See the <a href="voice-notice.html">Voice &amp; speech notice</a>.</p>

<h2>Children</h2>
<p>Spark Lingo is a general-audience app and is not directed at children under 13. It collects no personal information from anyone, children included.</p>

<h2>Your choices and rights</h2>
<ul>
<li><strong>See and copy your data:</strong> Profile → Your data → Export backup.</li>
<li><strong>Delete your data:</strong> Profile → Your data → Erase everything, or uninstall the app or clear site data.</li>
</ul>
<p>Because we hold no personal data about you, there is nothing for us to export, correct or delete on our side. If you believe otherwise, write to us and we will respond within 30 days.</p>

<h2>Changes</h2>
<p>If Spark Lingo ever adds accounts, sync, payments or any feature that sends your data to us, we will update this policy before that feature ships and ask for your consent where the law requires it.</p>
"""

TERMS = """
<h2>1. The service</h2>
<p>Spark Lingo is a free language-practice app: sentence lessons, spaced-repetition reviews, listening and sentence-building exercises, and short guides about each language. There are no accounts, purchases or subscriptions.</p>

<h2>2. Using it</h2>
<p>You may use Spark Lingo for personal learning, teaching and study. Please don't try to disrupt the service or the website that hosts it.</p>

<h2>3. Content and accuracy</h2>
<p>Course sentences come from the volunteer-written <a href="https://tatoeba.org">Tatoeba</a> collection and may contain occasional mistakes. The "Explore" guides are written by our editors and are still awaiting native-speaker review. Spark Lingo does not measure or certify your language level. Use "Report a problem" to flag errors.</p>

<h2>4. Licences</h2>
<p>Sentences and translations are © Tatoeba contributors under CC BY 2.0 FR; details are on the <a href="credits.html">Credits &amp; licences</a> page. The app's design and code belong to Spark Lingo.</p>

<h2>5. Your data</h2>
<p>Your progress is stored on your device, as described in the <a href="privacy.html">Privacy Policy</a>. You are responsible for exporting a backup if you want to keep it when changing devices.</p>

<h2>6. No warranty</h2>
<p>Spark Lingo is provided "as is", without warranties of any kind, to the extent the law allows. We are not liable for lost progress or indirect losses. Nothing in these terms limits rights you have under consumer law where you live.</p>

<h2>7. Changes</h2>
<p>We may update these terms. The effective date at the top shows the current version.</p>
"""

VOICE = """
<h2>Listening</h2>
<p>Spark Lingo reads sentences aloud with the text-to-speech voices on your device:</p>
<ul>
<li>On the web, it uses your browser's voices and prefers ones that run on your device. Some browsers only offer online voices for some languages. In that case the browser vendor (for example Google in Chrome) generates the audio and receives the sentence text, but nothing about you from Spark Lingo.</li>
<li>In the Android app, it uses Android's built-in speech engine.</li>
<li>If no voice is installed for a language, the app says so instead of reading the sentence in the wrong accent.</li>
</ul>
<p>These voices are computer-generated. They are not recordings of native speakers.</p>

<h2>Speaking practice (optional)</h2>
<p>Speaking practice is <strong>off</strong> by default; you can turn it on in Profile → Settings. When you tap "Say it", your browser's speech-recognition service turns your speech into text. For many browsers this service runs online, so your browser vendor (for example Google or Apple) processes the audio under its own privacy policy. Spark Lingo only receives the resulting text, compares it with the sentence on your device, and shows how many words matched. It does not record or store audio.</p>
<p>The word match is a simple comparison, not a pronunciation score or an assessment of your level. Speaking practice is not available inside the Android app yet.</p>
"""

DATA = """
<h2>Export a backup</h2>
<p>Open <strong>Profile → Your data → Export backup</strong>. On the web this downloads a file named <code>spark-lingo-backup-DATE.json</code>; in the Android app the backup is copied to your clipboard, so you can paste it into a note or an email.</p>
<p>The backup contains your settings, course progress, review schedule, daily XP and any sentences you flagged. It is plain JSON you can open in any text editor.</p>

<h2>Restore a backup</h2>
<p>Open <strong>Profile → Your data → Restore backup</strong> and choose the file, or paste the backup text in the Android app. Restoring replaces the progress on that device.</p>

<h2>What we hold</h2>
<p>Nothing. Spark Lingo has no accounts and no servers that store learner data, so there is no copy of your data for us to send.</p>
"""

DELETE = """
<h2>There is no account to delete</h2>
<p>Spark Lingo does not create accounts, so there is no account on our side and no data about you on our servers.</p>

<h2>Delete your progress</h2>
<ul>
<li>In the app: <strong>Profile → Your data → Erase everything</strong>, then confirm. This removes all courses, streaks and settings stored on that device. It cannot be undone unless you exported a backup.</li>
<li>Android: uninstall the app, or go to Settings → Apps → Spark Lingo → Storage → Clear storage.</li>
<li>Web: clear the site data for Spark Lingo in your browser settings.</li>
</ul>
"""

CREDITS = """
<h2>Sentences and translations</h2>
<p>Course sentences and their translations come from <a href="https://tatoeba.org">Tatoeba</a>, a collection of sentences and translations written by volunteers. They are licensed under <a href="https://creativecommons.org/licenses/by/2.0/fr/">Creative Commons Attribution 2.0 France (CC BY 2.0 FR)</a> by the Tatoeba contributors.</p>
<p><strong>Changes we made:</strong> we removed sentences that are unsafe for a general audience, in the wrong script, too long for beginners, or near-duplicates. We normalised whitespace, grouped sentences into themes and ordered them by difficulty. We did not rewrite the sentences. Every exercise offers a "View on Tatoeba" link so you can see the original sentence and its contributors.</p>

<h2>Explore guides</h2>
<p>The formal/casual comparisons, word families and culture notes were written by the Spark Lingo editors from standard references. They are awaiting native-speaker review.</p>

<h2>Fonts</h2>
<p>Bricolage Grotesque (© The Bricolage Grotesque Project Authors) and Plus Jakarta Sans (© The Plus Jakarta Sans Project Authors) are used under the <a href="../app/fonts/OFL.txt">SIL Open Font License 1.1</a>. Text in other scripts uses the fonts installed on your device.</p>

<h2>Audio</h2>
<p>Audio is generated by your device's own text-to-speech voices. Spark Lingo does not bundle recorded audio.</p>

<h2>Software</h2>
<p>The Android app is built with <a href="https://capacitorjs.com">Capacitor</a> (MIT licence) and <a href="https://github.com/capacitor-community/text-to-speech">@capacitor-community/text-to-speech</a> (MIT licence).</p>
"""

if __name__ == "__main__":
    page("privacy.html", "Privacy Policy", "How Spark Lingo handles your data", PRIVACY)
    page("terms.html", "Terms of Use", "The rules for using Spark Lingo", TERMS)
    page("voice-notice.html", "Voice & speech notice", "How listening and speaking practice work", VOICE)
    page("data-export.html", "Your data", "Export and restore your progress", DATA)
    page("account-deletion.html", "Deleting your data", "How to erase your progress", DELETE)
    page("credits.html", "Credits & licences", "Where Spark Lingo's content comes from", CREDITS)
