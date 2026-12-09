#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MAX_LINES=250
FAILED=0

echo "Checking file line limits (max ${MAX_LINES} lines)..."
while IFS= read -r -d '' file; do
  lines=$(wc -l < "$file" | tr -d ' ')
  if [ "$lines" -gt "$MAX_LINES" ]; then
    echo "FAIL: $file has $lines lines (limit: $MAX_LINES)"
    FAILED=1
  fi
done < <(find "$ROOT_DIR/Sources" "$ROOT_DIR/Tests" "$ROOT_DIR/scripts" -type f \( -name "*.swift" -o -name "*.sh" \) -print0)

echo "Checking for Vietnamese characters in Swift source files..."
python3 - "$ROOT_DIR/Sources" << 'PY'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1])
vi_re = re.compile(r'[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ]')
bad = []
for p in root.rglob('*.swift'):
    for idx, line in enumerate(p.read_text(encoding='utf-8').splitlines(), 1):
        if vi_re.search(line):
            bad.append(f"{p}:{idx}: {line.strip()}")
if bad:
    print("FAIL: Vietnamese characters detected in Swift sources:")
    print("\n".join(bad))
    sys.exit(1)
PY

if [ "$FAILED" -ne 0 ]; then
  exit 1
fi
echo "OK: All source/test/script files are <= ${MAX_LINES} lines and 100% English."
