import os
import shutil
from pathlib import Path


async def launch(p):
    paths = [os.getenv("ACADEMIC_NICESLIDES_CHROME"), os.getenv("LECTERN_CHROME")]
    paths.extend(shutil.which(name) for name in ("google-chrome", "chromium", "chromium-browser"))
    if os.name == "nt":
        for key in ("PROGRAMFILES", "PROGRAMFILES(X86)", "LOCALAPPDATA"):
            if root := os.getenv(key):
                paths.append(Path(root) / "Google/Chrome/Application/chrome.exe")
    else:
        paths.append("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
    for path in paths:
        if path and Path(path).is_file():
            return await p.chromium.launch(executable_path=str(path))
    return await p.chromium.launch()
