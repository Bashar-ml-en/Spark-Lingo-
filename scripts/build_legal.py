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
EFFECTIVE = "30 November 2026"
VERSION = "3.3"
# The company whose AI writes Sparky's replies (server: SPARKY_CHAT_PROVIDER).
# Must match SPARKY_AI in scripts/build_web.sh; that build refuses a mismatch.
AI_PROVIDER = os.environ.get("LEGAL_AI_PROVIDER", "groq")
AI_INFO = {
    "groq": {
        "name": "Groq",
        "model": "an open AI model (gpt-oss-120b) run by Groq",
        "terms": 'Groq says that <a href="https://console.groq.com/docs/your-data">by default it does not keep them</a>. It may log them for up to 30 days to fix reliability problems or investigate abuse.',
    },
    "anthropic": {
        "name": "Anthropic (Claude)",
        "model": "Anthropic's Claude model",
        "terms": 'Under its <a href="https://www.anthropic.com/legal/commercial-terms">commercial terms</a> Anthropic does not train its models on them. By default it <a href="https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data">deletes them within 30 days</a>, with exceptions such as suspected misuse.',
    },
}[AI_PROVIDER]
# Name the transcription provider actually configured on the server (AI_STT_*)
# before activating the voice_processing notice in legal_document_versions.
STT_PROVIDER = os.environ.get("LEGAL_STT_PROVIDER", "Groq (Whisper)").strip()
STT_TEXT = html.escape(STT_PROVIDER) if STT_PROVIDER else "a speech-to-text provider (not chosen yet; it will be named here before voice practice opens)"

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
    ("ai-notice.html", "Sparky AI notice"),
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
<p>Lessons, reviews and Explore need no account. Your progress stays on your device and is not sent to us, unless you use Sparky (below). There are no ads, no analytics and no tracking.</p>
<p><strong>Sparky</strong>, the optional AI conversation partner, is different. It needs an account, and what you say to Sparky is sent to our server and to the AI services listed below. Sparky works only after you agree to this.</p>

<h2>Without a Sparky account</h2>
<table>
<tr><th>Data</th><th>Where it lives</th><th>Why</th></tr>
<tr><td>Settings, lesson progress, review schedule, XP per day, flagged sentences and corrections you saved from Sparky</td><td>Your device only (browser storage or the Android app's storage)</td><td>To run the app and schedule reviews</td></tr>
</table>
<p>When you open Spark Lingo in a browser, our hosting provider (Vercel) delivers the app files and processes request data such as your IP address and browser type to do so. It may keep logs under its own <a href="https://vercel.com/legal/privacy-notice">privacy notice</a>. Fonts are served from our own files. We do not load third-party scripts, fonts or trackers.</p>

<h2>With a Sparky account</h2>
<table>
<tr><th>Data</th><th>Who processes it</th><th>Why and how long</th></tr>
<tr><td>Email address and sign-in tokens. If you sign in with Google: also the name, profile picture address and Google account ID that Google shares</td><td>Supabase (our database and authentication provider). Google handles its own sign-in page and learns that you signed in to Spark Lingo.</td><td>To sign you in. Kept until you delete your Sparky account.</td></tr>
<tr><td>Your Sparky messages and Sparky's replies, and short notes of the mistakes Sparky spotted</td><td>Supabase. Messages are also sent to {AI_INFO['name']} to write each reply.</td><td>So Sparky can continue the conversation and focus on what you find hard. Kept until you delete your Sparky account. {AI_INFO['terms']}</td></tr>
<tr><td>Voice recordings you send by holding the microphone</td><td>Conversation: {STT_TEXT}. Pronunciation drill: Microsoft Azure Speech.</td><td>To turn your speech into text, or to assess pronunciation. <strong>We do not store the audio.</strong> Microsoft says its real-time speech service <a href="https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/speech-service/speech-to-text/data-privacy-security">does not store it</a> either.</td></tr>
<tr><td>Text Sparky reads aloud</td><td>Microsoft Azure Speech</td><td>To generate Sparky's voice.</td></tr>
<tr><td>Usage counters (how many Sparky turns you used, and when)</td><td>Supabase</td><td>To give everyone a fair daily allowance. Kept until you delete your Sparky account.</td></tr>
<tr><td>Reports you send about a Sparky reply: Sparky's reply (with any correction, new word and suggestions shown with it), the reason you chose, the course language and the time</td><td>Supabase</td><td>To look into harmful or wrong replies. Your own message is not included, though a correction may quote words from it. Kept until you delete your Sparky account.</td></tr>
<tr><td>Consent records</td><td>Supabase</td><td>To record that you agreed, and when you withdrew. Kept until you delete your Sparky account.</td></tr>
</table>
<p>With each message, Sparky also sends {AI_INFO['name']} up to 40 sentences you have learned, so it can talk within your level, and which kinds of mistakes to focus on. It does not send your email address.</p>

<h2>Your choices</h2>
<ul>
<li><strong>Withdraw permission:</strong> Profile → Sparky account → Withdraw Sparky permissions. Our server then refuses Sparky requests until you agree again.</li>
<li><strong>Delete your Sparky account:</strong> Profile → Sparky account → Delete Sparky account. This permanently deletes your account, conversations, mistake notes, reports, usage counters and consent history from our database. Copies may remain in our database provider's backups until those expire.</li>
<li><strong>Your on-device data:</strong> Profile → Your data → Export backup, or Erase everything.</li>
<li><strong>Access or other requests:</strong> write to us at the address below; we answer within 30 days.</li>
</ul>

<h2>Children</h2>
<p>Spark Lingo is a general-audience app, not directed at children under 13. Sparky accounts are for people aged 13 or over, or older where local law requires.</p>

<h2>Changes</h2>
<p>If we add payments, analytics or anything else that sends your data to us, we will update this policy first and ask for consent where the law requires it.</p>
"""

TERMS = """
<h2>1. The service</h2>
<p>Spark Lingo is a language-practice app: sentence lessons, spaced-repetition reviews, listening and sentence-building exercises, short guides about each language, and Sparky, an optional AI conversation partner. Lessons are free and need no account. Sparky needs an account and includes a free daily allowance.</p>

<h2>2. Using it</h2>
<p>Use Spark Lingo for personal learning, teaching and study. Don't try to disrupt the service, get around the Sparky allowance, or use Sparky to create harmful content.</p>

<h2>3. Content and accuracy</h2>
<p>Course sentences come from the volunteer-written <a href="https://tatoeba.org">Tatoeba</a> collection and may contain occasional mistakes. The Explore guides are awaiting native-speaker review. <strong>Sparky is an AI and can be wrong</strong>; treat its corrections as suggestions. Pronunciation scores are estimates by Microsoft Azure Speech, not exam results. Spark Lingo does not certify your language level.</p>

<h2>4. Licences</h2>
<p>Sentences and translations are © Tatoeba contributors under CC BY 2.0 FR; see <a href="credits.html">Credits &amp; licences</a>. The app's design and code belong to Spark Lingo.</p>

<h2>5. Accounts and your data</h2>
<p>Lesson progress stays on your device, as described in the <a href="privacy.html">Privacy Policy</a>. Keep your Sparky sign-in email secure. You can delete your Sparky account at any time in the app.</p>

<h2>6. No warranty</h2>
<p>Spark Lingo is provided "as is", without warranties, to the extent the law allows. We are not liable for lost progress or indirect losses. Nothing here limits rights you have under consumer law where you live.</p>

<h2>7. Changes</h2>
<p>We may update these terms. The effective date at the top shows the current version.</p>
"""

AI = f"""
<h2>Sparky is an AI</h2>
<p>Sparky is not a person. It is an AI conversation partner. Replies are written by {AI_INFO['model']}, which our server calls on your behalf. Sparky can make mistakes, including in grammar, word choice and culture, so treat its corrections as suggestions.</p>

<h2>What Sparky does</h2>
<ul>
<li>Talks with you in your course language, using the sentences you have already learned plus at most one new word at a time.</li>
<li>Points out mistakes and shows a more natural way to say it. You can save any correction to your reviews; saved corrections stay on your device.</li>
<li>Can speak its replies with a computer-generated voice (Microsoft Azure Speech).</li>
<li>Can estimate your pronunciation with Microsoft Azure Pronunciation Assessment. These are machine estimates, not exam scores, and are not available for every language.</li>
</ul>

<h2>What is sent, and where</h2>
<p>When you agree, your messages, some of the sentences you have learned and your recent conversation are sent to our server (Supabase) and to {AI_INFO['name']}. Voice recordings are sent only if you also allow voice practice; the text of Sparky's replies goes to Microsoft Azure Speech when they are read aloud. Details and retention periods are in the <a href="privacy.html">Privacy Policy</a>.</p>

<h2>Your control</h2>
<p>Sparky works only after you agree. You can withdraw permission or delete your Sparky account at any time in Profile.</p>

<h2>Report a reply</h2>
<p>If Sparky says something offensive, harmful or wrong, choose <strong>Report</strong> under that reply and pick a reason. We save Sparky's reply and your reason with your account so we can look into it; the <a href="privacy.html">Privacy Policy</a> lists exactly what is stored. You can send up to 20 reports in 24 hours. You can also write to us at the address below.</p>
"""

VOICE = f"""
<h2>Listening in lessons</h2>
<p>In lessons, sentences are read aloud by the voices on your device. Spark Lingo prefers voices that run on your device. Some browsers only offer online voices for some languages; then the browser vendor (for example Google in Chrome) generates the audio from the sentence text. In the Android app, Android's own speech engine is used. These voices are computer-generated, not native-speaker recordings.</p>

<h2>Speaking with Sparky (optional)</h2>
<p>If you allow voice practice when you start Sparky, holding the microphone button records your voice until you let go (at most 30 seconds). The recording is sent to our server. In a conversation it then goes to {STT_TEXT} to be turned into text; in the pronunciation drill it goes to Microsoft Azure Speech to be assessed. <strong>We do not store your recordings.</strong> Sparky's own voice is generated by Microsoft Azure Speech from the text of its reply.</p>
<p>Voice practice is off until you turn it on. You can turn it on or off at any time in Profile → Sparky account → Voice practice with Sparky, and switch off spoken replies in Settings.</p>

<h2>Speaking in Practice (optional)</h2>
<p>In Practice → Speaking you can record yourself and compare it with the model. The recording stays in the app's memory on your device, is never uploaded or scored, and is dropped when you continue. Your microphone is used only after you press Record and allow it. This also works in the Android app.</p>

<h2>Speaking practice in lessons (optional)</h2>
<p>Lesson speaking practice is off by default. When on, your browser's own speech-recognition service turns your speech into text; Spark Lingo compares the text on your device and shows how many words matched in order. It is not a pronunciation score. It is not available inside the Android app.</p>
"""

DATA = """
<h2>On this device</h2>
<p>Open <strong>Profile → Your data → Export backup</strong>. On the web this downloads <code>spark-lingo-backup-DATE.json</code>; in the Android app the backup is copied to your clipboard. It contains your settings, progress, review schedule, daily XP, flagged sentences and saved Sparky corrections. Restore it with <strong>Restore backup</strong>.</p>

<h2>Your Sparky account</h2>
<p>Your Sparky account holds your email, your Sparky conversations, mistake notes, reports you sent, usage counters and consent records. To get a copy, write to us from the email address you sign in with; we will send it in a machine-readable format within 30 days.</p>
"""

DELETE = """
<h2>Delete your Sparky account</h2>
<p>In the app: <strong>Profile → Sparky account → Delete Sparky account</strong>, then confirm. This permanently deletes your account, conversations, mistake notes, reports, usage counters and consent history from our database. It cannot be undone. Copies may remain in our database provider's backups until those expire.</p>
<p>If you can no longer open the app, write to us from the email address you signed in with and we will delete the account within 30 days.</p>

<h2>Delete your on-device progress</h2>
<ul>
<li>In the app: <strong>Profile → Your data → Erase everything</strong>. This cannot be undone unless you exported a backup.</li>
<li>Android: uninstall the app, or Settings → Apps → Spark Lingo → Storage → Clear storage.</li>
<li>Web: clear the site data for Spark Lingo in your browser settings.</li>
</ul>
"""

CREDITS = """
<h2>Sentences and translations</h2>
<p>Course sentences and their translations come from <a href="https://tatoeba.org">Tatoeba</a>, a collection of sentences and translations written by volunteers. They are licensed under <a href="https://creativecommons.org/licenses/by/2.0/fr/">Creative Commons Attribution 2.0 France (CC BY 2.0 FR)</a> by the Tatoeba contributors.</p>
<p><strong>Changes we made:</strong> we removed sentences that are unsafe for a general audience, in the wrong script, too long for beginners, or near-duplicates. We normalised whitespace, grouped sentences into themes and ordered them by difficulty. We did not rewrite the sentences. Every exercise offers a "View on Tatoeba" link so you can see the original sentence and its contributors.</p>

<h2>Vocabulary and letters</h2>
<p>The word lists and letter notes were drafted for Spark Lingo with AI assistance. They have not yet been checked by native speakers, so some may be wrong. Example sentences come from Tatoeba.</p>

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
    page("ai-notice.html", "Sparky AI notice", "How the AI conversation partner works", AI)
    page("voice-notice.html", "Voice & speech notice", "How listening and speaking practice work", VOICE)
    page("data-export.html", "Your data", "Get a copy of your data", DATA)
    page("account-deletion.html", "Deleting your data", "Delete your Sparky account or on-device progress", DELETE)
    page("credits.html", "Credits & licences", "Where Spark Lingo's content comes from", CREDITS)
