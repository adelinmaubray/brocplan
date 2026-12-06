#!/usr/bin/env bash
set -u
H=event.is-very-good.org
IP=$(dig +short A "$H" | head -n1)

if [[ -z "$IP" ]]; then
  echo "DNS lookup for $H returned nothing, aborting."; exit 2
fi
echo "Testing $H at $IP"; echo

run() {
  local label=$1; shift
  echo "=== $label ==="
  openssl s_client -connect "$IP:443" "$@" -verify_hostname "$H" -verify_return_error </dev/null 2>&1 \
    | grep -E '^subject=|^verify error|Verify return code'
  echo "exit=${PIPESTATUS[0]}"
  echo
}

run "1. no SNI          (phone reaching the catch-all binding)" -noservername
run "2. wrong SNI       (middlebox forwarding another name)"   -servername foo.example.com
run "3. correct SNI     (control, must always pass)"           -servername "$H"
