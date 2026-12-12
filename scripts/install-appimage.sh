#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd -- "${script_dir}/.." && pwd)"
bundle_dir="${project_dir}/src-tauri/target/release/bundle/appimage"
artifacts=("${bundle_dir}"/Forge_*.AppImage)

if [[ ! -e "${artifacts[0]}" ]]; then
  echo "No Forge AppImage found. Run npm run desktop:appimage first." >&2
  exit 1
fi

artifact="${artifacts[0]}"
for candidate in "${artifacts[@]:1}"; do
  if [[ "${candidate}" -nt "${artifact}" ]]; then
    artifact="${candidate}"
  fi
done

programs_dir="${HOME}/Programs"
applications_dir="${HOME}/.local/share/applications"
icons_dir="${HOME}/.local/share/icons/hicolor/128x128/apps"
installed_appimage="${programs_dir}/Forge.AppImage"
desktop_file="${applications_dir}/forge.desktop"
temporary_desktop="$(mktemp)"
trap 'rm -f -- "${temporary_desktop}"' EXIT

install -Dm755 -- "${artifact}" "${installed_appimage}"
install -Dm644 -- "${project_dir}/src-tauri/icons/128x128.png" "${icons_dir}/forge.png"
sed "s|@APPIMAGE@|${installed_appimage}|g" "${project_dir}/packaging/forge.desktop.in" > "${temporary_desktop}"
install -Dm644 -- "${temporary_desktop}" "${desktop_file}"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "${applications_dir}" >/dev/null 2>&1 || true
fi

echo "Installed ${artifact}"
echo "Launcher: ${installed_appimage}"
echo "Desktop entry: ${desktop_file}"
