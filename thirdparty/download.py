#!/usr/bin/env python3
#
# Download dependencies from `deps.json`, because we don't want to store them in Git~
#

import hashlib
import shutil
import sys
import tempfile
import urllib.request
import zipfile
from json import load
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent


def main() -> None:
	with (BASE_DIR / "deps.json").open() as deps_file:
		dependencies = load(deps_file)

	for name, dependency in dependencies.items():
		target_dir = BASE_DIR / name
		if target_dir.exists():
			print(f"{target_dir} already exists, skipping...")
			continue

		url = dependency["url"]
		print(f"Downloading from {url}...")
		with tempfile.NamedTemporaryFile(suffix=".zip") as archive:
			with urllib.request.urlopen(url) as response:
				shutil.copyfileobj(response, archive)

			archive.seek(0)
			digest = hashlib.file_digest(archive, "sha256").hexdigest()  # type: ignore[arg-type]
			if digest != dependency["sha256"]:
				sys.exit(f"Unexpected hash for {url}! EXPECTED: {dependency['sha256']}, GOT: {digest}")

			archive.seek(0)
			with zipfile.ZipFile(archive) as zip_file:
				for member in zip_file.infolist():
					parts = Path(member.filename).parts
					if member.is_dir() or len(parts) <= 1:
						continue  # Skip directory and top-level entries
					member.filename = str(Path(*parts[1:]))
					zip_file.extract(member, target_dir)

		print(f"{name} unpacked into {target_dir}")


if __name__ == "__main__":
	main()