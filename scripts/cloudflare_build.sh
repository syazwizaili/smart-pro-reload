#!/usr/bin/env sh
set -eu

FLUTTER_HOME="${HOME}/flutter"

if [ ! -x "${FLUTTER_HOME}/bin/flutter" ]; then
  git clone https://github.com/flutter/flutter.git --branch stable --depth 1 "${FLUTTER_HOME}"
fi

export PATH="${FLUTTER_HOME}/bin:${PATH}"

flutter --version
flutter config --enable-web
flutter pub get
flutter build web --release
