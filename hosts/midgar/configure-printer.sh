set -euo pipefail

if lpstat -v "$PRINTER_QUEUE" 2>/dev/null | grep -Fq -- "$PRINTER_URI"; then
  exit 0
fi

if ! timeout 12 ipptool -q -T 5 "$PRINTER_URI" "$PRINTER_IPP_TEST" >/dev/null 2>&1; then
  echo "Brother printer is unavailable; queue setup will retry automatically."
  exit 0
fi

lpadmin -p "$PRINTER_QUEUE" -E -v "$PRINTER_URI" -m everywhere \
  -D "Brother DCP-J4250N" -o printer-is-shared=false
lpadmin -d "$PRINTER_QUEUE"
