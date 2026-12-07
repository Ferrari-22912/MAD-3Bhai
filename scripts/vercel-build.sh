#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${ROOT_DIR}/scripts/flutter-sdk.sh"
cd "${ROOT_DIR}"

build_args=(build web --release)

# These are public client-side values (the anon key is protected by Supabase
# RLS). Supplying neither builds the documented demo mode; supplying only one
# is almost certainly a deployment mistake, so fail with an actionable error.
if [[ -n "${SUPABASE_URL:-}" && -n "${SUPABASE_ANON_KEY:-}" ]]; then
  build_args+=(
    "--dart-define=SUPABASE_URL=${SUPABASE_URL}"
    "--dart-define=SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}"
  )
elif [[ -n "${SUPABASE_URL:-}" || -n "${SUPABASE_ANON_KEY:-}" ]]; then
  echo "Set both SUPABASE_URL and SUPABASE_ANON_KEY in Vercel, or unset both to deploy in demo mode." >&2
  exit 1
else
  echo "Building Recipe Bhai in demo mode (Supabase environment variables are not set)."
fi

flutter test --no-pub
flutter "${build_args[@]}"
node scripts/prepare_web_cache.mjs
