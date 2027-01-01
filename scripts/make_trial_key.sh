#!/bin/bash
# For the owner, once: makes the test key that signs every trial APK, so each
# one installs over the last, and helps to save it as two GitHub secrets
# (.github/workflows/trial-apk.yml). Never shows the key or its password.
#   bash scripts/make_trial_key.sh
# Running it again uses the key that is already there.
set -euo pipefail
umask 077

dir="${TRIAL_KEY_DIR:-$HOME/.spark-lingo-trial}"
page='https://github.com/Bashar-ml-en/Spark-Lingo-/settings/secrets/actions'

stop() { echo; echo "STOPPED: $1"; echo "Nothing else was done. Send a screenshot of this window."; exit 1; }
wait_for_enter() { echo; read -r -p "$1" _; }

opens() { openssl pkcs12 -in "$dir/trial.p12" -passin "file:$dir/password.txt" -noout >/dev/null 2>&1; }

echo
echo "Step 1 of 3: the key"
if [ -e "$dir/trial.p12" ]; then
  opens || stop "there is a key in $dir, but its password does not open it."
  echo "  OK: your key was already made. It is used again."
else
  work="$(mktemp -d)"
  trap 'rm -f "$work"/key.pem "$work"/cert.pem "$work"/trial.p12 "$work"/password.txt; rmdir "$work" 2>/dev/null || true' EXIT
  openssl rand -hex 16 | tr -d '\n' > "$work/password.txt"
  openssl req -x509 -newkey rsa:2048 -sha256 -days 10000 -nodes -subj "/CN=Spark Lingo trial" \
    -keyout "$work/key.pem" -out "$work/cert.pem" 2>/dev/null || stop "the key could not be made."
  openssl pkcs12 -export -name trial -inkey "$work/key.pem" -in "$work/cert.pem" \
    -keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1 \
    -out "$work/trial.p12" -passout "file:$work/password.txt" || stop "the key could not be saved."
  mkdir -p "$dir"
  cp "$work/password.txt" "$dir/password.txt"
  cp "$work/trial.p12" "$dir/trial.p12"
  opens || stop "the new key does not open with its password."
  echo "  OK: your test key is made."
fi
echo "  It is in $dir"

# $1 step, $2 secret's name, $3 what was copied
save_secret() {
  echo
  echo "Step $1 of 3: the secret $2"
  echo "  The $3 is copied. Do not copy anything else until it is saved."
  wait_for_enter "  Press Enter to open GitHub in your browser... "
  open "$page/new"
  echo
  echo "  On the GitHub page:"
  echo "    Name:    type  $2"
  echo "    Secret:  paste with Cmd+V"
  echo "    Then press the green button: Add secret"
  echo "  If GitHub says the name already exists, open the list and press its pencil:"
  echo "    $page"
  wait_for_enter "  When it is saved, press Enter here... "
}

base64 -i "$dir/trial.p12" | tr -d '\n' | pbcopy
save_secret 2 TRIAL_KEYSTORE_BASE64 key
tr -d '\n' < "$dir/password.txt" | pbcopy
save_secret 3 TRIAL_KEYSTORE_PASSWORD password
# The password does not stay on the clipboard.
printf '' | pbcopy

open "$page"
echo
echo "DONE. GitHub's list should now show both names under Repository secrets:"
echo "    TRIAL_KEYSTORE_BASE64"
echo "    TRIAL_KEYSTORE_PASSWORD"
echo "Keep a private copy of the folder $dir, for example in a password manager."
