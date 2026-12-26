/*
 * Copyright 2026 vfox-chaosblade contributors
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

"use strict";

// The Pages build renders both videos and the artwork before generating localized HTML.
const { createCanvas } = require("@napi-rs/canvas");
const { spawn } = require("node:child_process");
const { music } = require("./music");
const { createHash } = require("node:crypto");
const { once } = require("node:events");
const { readFileSync, renameSync, writeFileSync } = require("node:fs");
const { join } = require("node:path");
const { duration, steps } = require("./tour.json");

const assets = join(__dirname, "assets");
const source = createHash("sha256").update(readFileSync(join(__dirname, "tour.json"))).digest("hex");
const canvas = createCanvas(1280, 720);
const ctx = canvas.getContext("2d");
const fps = 24;
// Both WebPs load before playback. Keep the glass texture without encoding every grain.
const pageImageQuality = 84;

const mono = '"Menlo", "DejaVu Sans Mono", monospace';
const sans = '"Helvetica Neue", "DejaVu Sans", sans-serif';
const ease = n => 1 - (1 - Math.max(0, Math.min(n, 1))) ** 3;

function text(value, x, y, size, color, font = mono, weight = 500, limit = 1180 - x) {
  ctx.font = weight + " " + size + "px " + font;
  if (ctx.measureText(value).width > limit) throw Error("Line too long: " + value + " (" + ctx.measureText(value).width + " > " + limit + ")");
  ctx.fillStyle = color;
  ctx.fillText(value, x, y);
}

function rect(x, y, width, height, r, fill) {
  ctx.beginPath();
  ctx.roundRect(x, y, width, height, r);
  ctx.fillStyle = fill;
  ctx.fill();
}

function gradient(g, colors) {
  for (const [at, color] of colors) g.addColorStop(at, color);
  return g;
}

const linen = "#fffaf3";
const amber = "#ff9c48";

function mark(x, y, scale) {
  ctx.save();
  ctx.translate(x, y);
  ctx.transform(scale, 0, -0.36 * scale, scale, 0, 0);
  for (let i = 0; i < 3; i++) rect(i * 21, 7 * i, 13, 56 - i * 14, 1, amber);
  ctx.restore();
}

// A light source behind ribbed optical glass. Generate the lens once, then
// move the refraction boundary across the still on the title frame.
function artwork() {
  const art = createCanvas(960, 960);
  const g = art.getContext("2d");
  const glow = (x, y, r, colors) => gradient(g.createRadialGradient(x, y, 0, x, y, r), colors);
  g.fillStyle = glow(490, 510, 560, [[0, "#fb6924"], [.45, "#692619"], [.88, "#17191c"], [1, "#111417"]]);
  g.fillRect(0, 0, 960, 960);
  g.save();
  g.translate(484, 472);
  g.rotate(-0.32);
  g.fillStyle = gradient(g.createLinearGradient(0, -330, 0, 330),
    [[0, "#fff2c6"], [.21, "#ffb34a"], [.47, "#ff6825"], [.76, "#e52f09"], [1, "#9c1812"]]);
  g.beginPath();
  g.arc(0, 0, 328, 0, Math.PI * 2);
  g.fill();
  g.lineWidth = 2;
  g.strokeStyle = "#ffd2a77f";
  for (const r of [358, 425]) {
    g.beginPath();
    g.arc(0, 0, r, 0, Math.PI * 2);
    g.stroke();
  }
  g.restore();
  // Cut differently angled planes into the same glowing disc.
  for (let i = 0; i < 3; i++) {
    g.save();
    g.transform(1, 0, -0.39, 1, 348 + 146 * i, 301 + 46 * i);
    g.fillStyle = gradient(g.createLinearGradient(0, 0, 64, 370),
      [[0, "#fffacb"], [.012, "#fcaf63"], [.47, "#923627"], [1, "#160e14"]]);
    g.shadowColor = "#701d0d9c";
    g.shadowBlur = 25;
    g.shadowOffsetY = 15;
    g.fillRect(0, 0, 100, 384 - 92 * i);
    g.fillStyle = "#fff8deb0";
    g.fillRect(0, 0, 3, 384 - 92 * i);
    g.restore();
  }
  const snapshot = createCanvas(960, 960);
  snapshot.getContext("2d").drawImage(art, 0, 0);
  for (let x = 50; x <= 446; x += 36) {
    const shift = 29 * Math.sin(x / 255);
    g.drawImage(snapshot, x + shift, 0, 16, 960, x, 0, 36, 960);
    g.fillStyle = gradient(g.createLinearGradient(x, 0, x + 36, 0),
      [[0, "#130e1f84"], [.05, "#fff1c978"], [.25, "#ffffff12"], [.73, "#08081c2d"], [1, "#120e1f89"]]);
    g.fillRect(x, 0, 36, 960);
  }
  const grain = g.getImageData(0, 0, 960, 960);
  let seed = 766;
  for (let i = 0; i < grain.data.length; i += 4) {
    seed = (1664525 * seed + 1013904223) >>> 0;
    const value = (seed / 4294967296 - .5) * 18;
    for (let c = 0; c < 3; c++) grain.data[i + c] += value;
  }
  g.putImageData(grain, 0, 0);
  return art;
}

function cover(art, time) {
  rect(0, 0, 1280, 720, 0, "#111417");
  const zoom = 1 + (1 - ease(time / 2.4)) * .24;
  ctx.save();
  ctx.translate(953, 335);
  ctx.scale(zoom, zoom);
  ctx.drawImage(art, -395, -395, 790, 790);
  const x = 800 * ease(time / 3.5) - 420;
  rect(x - 120, -396, 156, 793, 0, gradient(ctx.createLinearGradient(x - 120, 0, x + 36, 0),
    [[0, "#fff0cf00"], [.95, "#fff0cf36"], [1, "#fff0cf00"]]));
  ctx.restore();
  rect(535, 0, 200, 720, 0, gradient(ctx.createLinearGradient(535, 0, 735, 0), [[0, "#111417"], [1, "#11141700"]]));
  ctx.save();
  ctx.translate(0, (1 - ease(time / .8)) * 60);
  mark(89, 91, .82);
  text("vfox-chaosblade", 153, 128, 32, linen);
  text("Chaos", 62, 318, 143, linen, sans, 700);
  text("Blade", 62, 459, 143, amber, sans, 700);
  text("1.8.0    /    macOS    /    Bash", 72, 550, 27, "#ffcfab");
  ctx.restore();
}

function chapter(art, index, elapsed) {
  const { title, commands, output } = steps[index];
  rect(0, 0, 1280, 720, 0, "#111417");
  ctx.drawImage(art, 828, -282, 583, 583);
  rect(815, 0, 465, 307, 0, gradient(ctx.createLinearGradient(0, 0, 0, 236), [[0, "#11141740"], [1, "#111417"]]));
  mark(89, 43, .6);
  text("vfox-chaosblade", 143, 71, 29, linen);
  text("0" + index + "   /   0" + (steps.length - 1), 70, 175, 29, amber);
  text(title, 296, 185 + 20 * (1 - ease(elapsed / .45)), 77, linen, sans, 700);
  rect(68, 238, 1144, 299, 8, "#1d2023");
  rect(68, 238, 6, 299, 2, amber);
  let remaining = Math.round(Math.max(0, elapsed - .24) * 18);
  let y = 328;
  for (const cmd of commands) {
    if (remaining < 0) break;
    const value = cmd.slice(0, remaining);
    text("$", 102, y, 41, amber);
    text(value, 147, y, 43, linen);
    if (remaining < cmd.length) rect(151 + ctx.measureText(value).width, y - 35, 5, 39, 0, amber);
    y += 66;
    remaining -= cmd.length + 5;
  }
  if (remaining > 0) {
    ctx.globalAlpha = ease(remaining / 6);
    for (const line of output) {
      text(line, 106, y + 19, 39, "#ffd7ac");
      y += 56;
    }
    ctx.globalAlpha = 1;
  }
  for (let i = 1; i < steps.length; i++) {
    rect(65 + 231 * (i - 1), 568, 219, 5, 2, i <= index ? amber : "#42464a");
  }
}

// Show the poster and representative frames without a complete encode.
async function render() {
  const art = artwork();
  cover(art, 2.4);
  const poster = canvas.toBuffer("image/webp", pageImageQuality);
  if (process.argv.includes("--preview")) {
    writeFileSync("cover.webp", poster);
    for (const [i, step] of steps.entries()) {
      if (i === 0) continue;
      const end = steps[i + 1]?.at ?? duration;
      chapter(art, i, end - step.at - 1);
      writeFileSync(step.id + ".webp", canvas.toBuffer("image/webp", 92));
    }
    return;
  }
  const temporary = ext => join(__dirname, "tour.partial." + ext);
  // Give every chapter a keyframe. A short first group helps the player start
  // while the rest of the video is still downloading.
  const keyframes = [0, 1, ...steps.slice(1).map(step => step.at)];
  const scoreHash = createHash("sha256").update(readFileSync(join(__dirname, "music.js"))).digest("hex");
  const track = music(duration, steps);
  const shared = [
    "-map", "0:v:0", "-map", "1:a:0",
    "-fflags", "+bitexact", "-pix_fmt", "yuv420p", "-g", String(5 * fps),
    "-force_key_frames", keyframes.join(","), "-metadata", "comment=tour.json:" + source + " music.js:" + scoreHash
  ];
  const encoder = spawn("ffmpeg", [
    "-loglevel", "error", "-y", "-f", "rawvideo", "-pixel_format", "rgba",
    "-video_size", "1280x720", "-framerate", String(fps), "-i", "-", ...track.input,
    ...shared, ...track.mp4, "-c:v", "libx264", "-threads", "4", "-profile:v", "high", "-level:v", "3.1",
    "-preset", "slow", "-crf", "19", "-movflags", "+faststart", temporary("mp4"),
    ...shared, ...track.webm, "-c:v", "libvpx-vp9", "-crf", "32", "-b:v", "0", "-row-mt", "1",
    "-threads", "4", "-cpu-used", "2",
    // Let browsers seek to a chapter before the full WebM has downloaded.
    "-cues_to_front", "1", temporary("webm")
  ], { stdio: ["pipe", "inherit", "inherit"] });
  encoder.once("close", track.remove);
  const done = once(encoder, "close");
  for (let frame = 0; frame < duration * fps; frame++) {
    const time = frame / fps;
    const index = steps.findLastIndex(step => step.at <= time);
    if (index === 0) cover(art, time);
    else chapter(art, index, time - steps[index].at);
    if (!encoder.stdin.write(canvas.data())) await once(encoder.stdin, "drain");
  }
  encoder.stdin.end();
  const [status] = await done;
  if (status !== 0) throw new Error("FFmpeg failed");
  for (const ext of ["mp4", "webm"]) renameSync(temporary(ext), join(assets, "tour." + ext));
  writeFileSync(join(assets, "tour.webp"), poster);
  writeFileSync(join(assets, "spectrum.webp"), art.toBuffer("image/webp", pageImageQuality));
}

render().catch(error => { console.error(error); process.exitCode = 1; });
