#!/usr/bin/env python3
"""Build an installable ZIP containing only the KORD addon directory."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
version = next(line.split(':', 1)[1].strip() for line in (root / 'KORD/KORD.toc').read_text().splitlines() if line.startswith('## Version:'))
output = root / 'dist' / f'KORD-{version}.zip'
output.parent.mkdir(exist_ok=True)
with ZipFile(output, 'w', ZIP_DEFLATED) as archive:
    for path in sorted((root / 'KORD').rglob('*')):
        if path.is_file() and path.suffix in {'.lua', '.toc', '.tga'}:
            archive.write(path, path.relative_to(root))
print(output)
