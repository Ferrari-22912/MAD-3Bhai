#!/usr/bin/env bash
# Shared Flutter SDK bootstrap for Vercel's Linux build image.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.44.0}"
FLUTTER_CACHE_ROOT="${XDG_CACHE_HOME:-${HOME}/.cache}"
FLUTTER_SDK_DIR="${FLUTTER_SDK_DIR:-${FLUTTER_CACHE_ROOT}/flutter-sdk-${FLUTTER_VERSION}}"

if [[ ! -x "${FLUTTER_SDK_DIR}/bin/flutter" ]]; then
  mkdir -p "${FLUTTER_CACHE_ROOT}"
  temp_dir="$(mktemp -d)"
  trap 'rm -rf "${temp_dir}"' EXIT
  archive="${temp_dir}/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
  archive_url="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"

  echo "Downloading Flutter ${FLUTTER_VERSION}..."
  curl --fail --location --retry 3 --retry-delay 2 \
    --output "${archive}" "${archive_url}"
  tar -xJf "${archive}" -C "${temp_dir}"

  # The archive expands to a directory named 'flutter'. Replace an incomplete
  # cache entry if one was left behind by an interrupted previous build.
  mkdir -p "$(dirname "${FLUTTER_SDK_DIR}")"
  rm -rf "${FLUTTER_SDK_DIR}"
  mv "${temp_dir}/flutter" "${FLUTTER_SDK_DIR}"
  rm -rf "${temp_dir}"
  trap - EXIT
fi

export FLUTTER_SDK_DIR
export PATH="${FLUTTER_SDK_DIR}/bin:${PATH}"
export CI=true

# The SDK archive contains its own Git checkout. Vercel may unpack the cache
# as a different user from the build process, which triggers Git's safe.directory
# ownership check when Flutter runs git to report its version/channel.
git config --global --add safe.directory "${FLUTTER_SDK_DIR}"
export FLUTTER_SUPPRESS_ANALYTICS=true

flutter config --no-analytics
flutter --version
