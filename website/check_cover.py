# Copyright 2026 vfox-chaosblade contributors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Check both covers and the transition from the static poster to native playback."""

import os
import shutil
import subprocess
import tempfile
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread

SITE = Path(__file__).resolve().parents[1] / "_site"
PROBE = """
<script>
// The site script is deferred. Measure the unenhanced poster before that script runs.
const player = document.querySelector(".player");
const movie = player.querySelector("video");
function measureNarrowPlayer() {
  player.style.boxSizing = "content-box";
  player.style.width = "320px";
  const {width, height} = movie.getBoundingClientRect();
  player.style.removeProperty("width");
  player.style.removeProperty("box-sizing");
  return {width, height, controls: movie.controls};
}
const initial = measureNarrowPlayer();
document.addEventListener("DOMContentLoaded", () => {
  try {
    const label = document.querySelector(".play-label");
    const duration = label.querySelector("small");
    const icon = label.querySelector("svg path");
    // Use the computed sRGB colors, including the SVG's inherited currentColor.
    const ctx = document.createElement("canvas").getContext("2d", {willReadFrequently: true});
    function luminance(color) {
      ctx.clearRect(0, 0, 1, 1);
      ctx.fillStyle = color;
      ctx.fillRect(0, 0, 1, 1);
      const [r, g, b, a] = ctx.getImageData(0, 0, 1, 1).data;
      if (a !== 255) throw Error("expected opaque cover colors");
      const linear = c => c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4;
      return .2126 * linear(r / 255) + .7152 * linear(g / 255) + .0722 * linear(b / 255);
    }
    const bg = luminance(getComputedStyle(label).backgroundColor);
    for (const [name, element, property, minimum] of [
      ["play label", label, "color", 4.5],
      ["duration", duration, "color", 4.5],
      ["play icon", icon, "fill", 3],
    ]) {
      if (!element.checkVisibility({opacityProperty: true, visibilityProperty: true}))
        throw Error(name + " is hidden");
      const fg = luminance(getComputedStyle(element)[property]);
      const ratio = (Math.max(fg, bg) + .05) / (Math.min(fg, bg) + .05);
      if (ratio < minimum) throw Error(name + " contrast " + ratio.toFixed(2));
    }
    // A 320 px poster should stay at 16:9 both before and after enhancement.
    const ready = measureNarrowPlayer();
    for (const state of [initial, ready]) {
      if (state.width !== 320 || Math.abs(state.height - 180) > 1)
        throw Error("poster dimensions: " + state.width + " × " + state.height);
    }
    if (!initial.controls || ready.controls) throw Error("unexpected poster controls");
    label.closest("button").click();
    const active = measureNarrowPlayer();
    if (!active.controls || active.width !== 320 || active.height < 244)
      throw Error("no space for native controls below the video");
    document.title = "cover passed";
  } catch (error) {
    document.title = error.message;
  }
});
</script>
"""


def check_page(chrome, profile, url):
    dom = subprocess.check_output(
        [
            chrome,
            "--headless",
            "--disable-background-networking",
            "--no-first-run",
            f"--user-data-dir={profile}",
            "--dump-dom",
            url,
        ],
        text=True,
        timeout=40,
    )
    title = dom.partition("<title>")[2].partition("</title>")[0]
    if title != "cover passed":
        raise RuntimeError(f"{url}: {title}")
    print(f"{url}: {title}")


def check():
    chrome = os.environ.get("CHROME_BIN", "google-chrome")
    with tempfile.TemporaryDirectory(dir=SITE.parent) as tmp:
        site = shutil.copytree(SITE, Path(tmp) / "site")
        routes = ("index.html", "en/index.html")
        for route in routes:
            page = site / route
            source = page.read_text(encoding="utf-8")
            page.write_text(
                source.replace("</body>", PROBE + "</body>"), encoding="utf-8"
            )

        handler = partial(SimpleHTTPRequestHandler, directory=site)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                for route in routes:
                    url = f"http://127.0.0.1:{server.server_port}/{route}"
                    check_page(chrome, Path(tmp) / "profile", url)
            finally:
                server.shutdown()
                thread.join()


if __name__ == "__main__":
    check()
