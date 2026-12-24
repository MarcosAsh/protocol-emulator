// The live die: die.bin from demo/live_die.py, drawn with WebGL. Cells are coloured
// faintly by block, and a net that switches lights its wires and the cell driving it, then
// fades. Coordinates are in the file's steps (step_nm), y up. Each cell knows the
// src line it came from, which the search box lights.
"use strict";

const $ = (id) => document.getElementById(id);
const NONE = 0xffff;

// ---- the file ----

async function load(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(url + ": " + response.status);
  let bytes = new Uint8Array(await response.arrayBuffer());
  // a server may have undone the gzip already
  if (bytes[0] === 0x1f && bytes[1] === 0x8b) {
    const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
    bytes = new Uint8Array(await new Response(stream).arrayBuffer());
  }
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const headLength = view.getUint32(4, true);
  const head = JSON.parse(new TextDecoder().decode(bytes.subarray(8, 8 + headLength)));
  let at = 8 + headLength;
  at += (4 - (at % 4)) % 4;
  const sections = head.sections.map((size) => {
    const section = bytes.subarray(at, at + size);
    at += size;
    return section;
  });
  return decode(head, sections);
}

function varints(bytes) {
  const out = [];
  let n = 0;
  let shift = 0;
  for (let i = 0; i < bytes.length; i++) {
    const b = bytes[i];
    n += (b & 0x7f) * 2 ** shift;
    if (b & 0x80) {
      shift += 7;
    } else {
      out.push(n);
      n = 0;
      shift = 0;
    }
  }
  return out;
}

const unzigzag = (z) => (z % 2 ? -(z + 1) / 2 : z / 2);

function decode(head, [geometry, cellInfo, drivers, counts, wires, flips, origins]) {
  const n = head.cells;
  const g = new DataView(geometry.buffer, geometry.byteOffset, geometry.byteLength);
  const x = new Uint16Array(n), y = new Uint16Array(n), w = new Uint16Array(n), h = new Uint16Array(n);
  for (let i = 0; i < n; i++) {
    x[i] = g.getUint16(8 * i, true);
    y[i] = g.getUint16(8 * i + 2, true);
    w[i] = g.getUint16(8 * i + 4, true);
    h[i] = g.getUint16(8 * i + 6, true);
  }
  const block = cellInfo.slice(0, n);
  const c = new DataView(cellInfo.buffer, cellInfo.byteOffset + n, 2 * n);
  const master = new Uint16Array(n);
  for (let i = 0; i < n; i++) master[i] = c.getUint16(2 * i, true);

  const nets = head.nets;
  const driver = new Uint16Array(nets);
  let d = 0;
  varints(drivers).forEach((delta, i) => (driver[i] = d += delta));
  const segmentCounts = varints(counts);
  const segStart = new Uint32Array(nets + 1);
  segmentCounts.forEach((count, i) => (segStart[i + 1] = segStart[i] + count));
  const total = segStart[nets];
  const layer = new Uint8Array(total);
  const seg = new Uint16Array(4 * total);
  const v = varints(wires);
  let k = 0;
  for (let net = 0; net < nets; net++) {
    let px = 0, py = 0;
    for (let s = segStart[net]; s < segStart[net + 1]; s++) {
      layer[s] = v[k];
      const x1 = px + unzigzag(v[k + 1]);
      const y1 = py + unzigzag(v[k + 2]);
      seg[4 * s] = x1;
      seg[4 * s + 1] = y1;
      seg[4 * s + 2] = x1 + unzigzag(v[k + 3]);
      seg[4 * s + 3] = y1 + unzigzag(v[k + 4]);
      px = x1;
      py = y1;
      k += 5;
    }
  }

  const f = varints(flips);
  const cycles = head.cycles;
  const flipStart = new Uint32Array(cycles + 1);
  const flip = new Uint16Array(f.length);
  let m = 0;
  let p = 0;
  for (let cycle = 0; cycle < cycles; cycle++) {
    const count = f[p++];
    flipStart[cycle] = m;
    let net = -1;
    for (let i = 0; i < count; i++) flip[m++] = net += f[p++] + 1;
  }
  flipStart[cycles] = m;
  // an index into head.sources, the top bit set when it is only the nearest named cell's
  const origin = new Uint16Array(n).fill(NONE);
  if (origins) {
    const o = new DataView(origins.buffer, origins.byteOffset, origins.byteLength);
    for (let i = 0; i < n; i++) origin[i] = o.getUint16(2 * i, true);
  }
  return { head, x, y, w, h, block, master, driver, segStart, layer, seg, flipStart, flip, origin };
}

// ---- colours ----

function hex(colour) {
  const v = parseInt(colour.slice(1), 16);
  return [((v >> 16) & 255) / 255, ((v >> 8) & 255) / 255, (v & 255) / 255];
}
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);

// the die is dark in both themes, so the lights show
const DIE = [0.035, 0.043, 0.063];
const MACRO = [0.085, 0.1, 0.14];
const EDGE = [0.3, 0.34, 0.42];
const WHITE = [1, 1, 1];
const FOUND = [1, 0.38, 0.28];
const WIRES = [[0.5, 0.56, 0.78], [0.5, 0.52, 0.8], [0.4, 0.7, 0.74], [0.8, 0.64, 0.4]];
const LABEL = "#aab2c0";

// ---- the page ----

const state = {
  data: null,
  cycle: 0,
  playing: false,
  speed: 40,
  carry: 0,
  size: { width: 1, height: 1, dpr: 1 },
  view: { cx: 0, cy: 0, s: 1 },
  fit: 1,
  picked: -1,
  probed: null,
  query: "",
  showWires: true,
  showCells: true,
  baseDirty: true,
  overDirty: true,
  scrubDirty: true,
};

const stage = $("stage");
const canvas = $("die");
const over = $("over");
const overCtx = over.getContext("2d");
const scrub = $("scrub");
const scrubCtx = scrub.getContext("2d");
let base = null;
let live = null;

function fitCanvas(c, width, height) {
  const dpr = window.devicePixelRatio || 1;
  c.width = Math.max(1, Math.round(width * dpr));
  c.height = Math.max(1, Math.round(height * dpr));
  return dpr;
}

function measure() {
  const { width, height } = canvas.getBoundingClientRect();
  let dpr = 1;
  for (const c of [canvas, $("lights"), over]) dpr = fitCanvas(c, width, height);
  state.size = { width, height, dpr };
  state.baseDirty = state.overDirty = true;
}

function toDie(clientX, clientY) {
  const r = canvas.getBoundingClientRect();
  const { cx, cy, s } = state.view;
  return [(clientX - r.left - r.width / 2) / s + cx, cy - (clientY - r.top - r.height / 2) / s];
}

function toScreen(x, y) {
  const { cx, cy, s } = state.view;
  return [(x - cx) * s + state.size.width / 2, (cy - y) * s + state.size.height / 2];
}

function moved() {
  state.baseDirty = state.overDirty = true;
  render();
}

function fitView() {
  const [dw, dh] = state.data.head.die;
  const { width, height } = state.size;
  const s = Math.min(width / dw, height / dh) * 0.97;
  state.fit = s;
  state.view = { cx: dw / 2, cy: dh / 2, s };
  state.baseDirty = state.overDirty = true;
}

// ---- drawing ----

// Two triangles a rectangle or wire, since instancing is slow without a GPU. A wire runs from
// box.xy to box.zw, and one under a pixel wide is drawn a pixel wide and fainter.
const ROW = 2048; // items in a row of the textures
const VERTEX = `#version 300 es
precision highp float;
uniform highp sampler2D boxes;
uniform highp sampler2D colours;
uniform vec4 view;  // the centre, and clip units per step
uniform vec2 wire;  // half a wire's width in steps, 0 for rectangles, and half a pixel
out vec4 shade;
void main() {
  int item = gl_VertexID / 6, k = gl_VertexID % 6;
  ivec2 place = ivec2(item % ${ROW}, item / ${ROW});
  vec4 box = texelFetch(boxes, place, 0);
  shade = texelFetch(colours, place, 0);
  vec2 corner = vec2(k == 1 || k == 2 || k == 4, k == 2 || k == 4 || k == 5);
  vec2 at = box.xy + corner * box.zw;
  if (wire.x > 0.0) {
    float half_width = max(wire.x, wire.y);
    vec2 low = min(box.xy, box.zw) - half_width;
    vec2 high = max(box.xy, box.zw) + half_width;
    at = mix(low, high, corner);
    shade.a *= clamp(wire.x / wire.y, 0.0, 1.0) * 0.8 + 0.2;
  }
  gl_Position = vec4((at - view.xy) * view.zw, 0.0, 1.0);
}`;
const FRAGMENT = `#version 300 es
precision mediump float;
in vec4 shade;
out vec4 colour;
void main() { colour = vec4(shade.rgb * shade.a, shade.a); }`;
const WIRE = 5; // half of about 0.3 um, in steps

function painter(target) {
  const gl = target.getContext("webgl2", { antialias: true, premultipliedAlpha: true });
  if (!gl) throw new Error("this page needs WebGL 2");
  const program = gl.createProgram();
  for (const [type, text] of [[gl.VERTEX_SHADER, VERTEX], [gl.FRAGMENT_SHADER, FRAGMENT]]) {
    const shader = gl.createShader(type);
    gl.shaderSource(shader, text);
    gl.compileShader(shader);
    gl.attachShader(program, shader);
  }
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program));
  gl.useProgram(program);
  gl.enable(gl.BLEND);
  const view = gl.getUniformLocation(program, "view");
  const wire = gl.getUniformLocation(program, "wire");

  gl.uniform1i(gl.getUniformLocation(program, "boxes"), 0);
  gl.uniform1i(gl.getUniformLocation(program, "colours"), 1);
  gl.bindVertexArray(gl.createVertexArray());

  function batch() {
    const textures = [gl.createTexture(), gl.createTexture()];
    let count = 0, rows = 0;
    const bind = () => textures.forEach((t, unit) => {
      gl.activeTexture(gl.TEXTURE0 + unit);
      gl.bindTexture(gl.TEXTURE_2D, t);
    });
    return {
      set({ box, colour }, n) {
        count = n;
        if (!n) return;
        bind();
        const need = Math.ceil(n / ROW);
        const kinds = [[gl.RGBA32F, gl.FLOAT, box], [gl.RGBA8, gl.UNSIGNED_BYTE, colour]];
        kinds.forEach(([format, type, from], unit) => {
          gl.activeTexture(gl.TEXTURE0 + unit);
          if (need > rows) {
            gl.texImage2D(gl.TEXTURE_2D, 0, format, ROW, need, 0, gl.RGBA, type, null);
            gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
            gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
          }
          gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, ROW, need, gl.RGBA, type, from);
        });
        rows = Math.max(rows, need);
      },
      draw(halfWidth = 0) {
        if (!count) return;
        bind();
        gl.uniform2f(wire, halfWidth, 0.5 / (state.view.s * state.size.dpr));
        gl.drawArrays(gl.TRIANGLES, 0, 6 * count);
      },
    };
  }

  function begin() {
    const { cx, cy, s } = state.view;
    const { width, height } = state.size;
    gl.viewport(0, 0, target.width, target.height);
    gl.clearColor(0, 0, 0, 0);
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.uniform4f(view, cx, cy, (2 * s) / width, (2 * s) / height);
  }
  return { gl, batch, begin };
}

// boxes and colours for n items, in whole rows of the textures
function room(n) {
  const size = 4 * ROW * Math.ceil(Math.max(1, n) / ROW);
  return { box: new Float32Array(size), colour: new Uint8Array(size) };
}

function putColour(out, i, c, a) {
  out[4 * i] = c[0] * 255;
  out[4 * i + 1] = c[1] * 255;
  out[4 * i + 2] = c[2] * 255;
  out[4 * i + 3] = a * 255;
}

// ---- the die at rest, drawn again only when the view moves ----

function makeBase(d) {
  const paint = painter(canvas);
  const n = d.head.cells;
  const blocks = d.head.blocks.map(([, colour]) => hex(colour));
  const sram = blocks.length - 1;
  const all = room(n);
  for (let i = 0; i < n; i++) {
    all.box.set([d.x[i], d.y[i], d.w[i], d.h[i]], 4 * i);
    putColour(all.colour, i, blocks[d.block[i]], d.block[i] === sram ? 0 : 0.27);
  }
  const cells = paint.batch();
  cells.set(all, n);

  const total = d.layer.length;
  const routed = room(total);
  routed.box.set(d.seg);
  for (let s = 0; s < total; s++) putColour(routed.colour, s, WIRES[Math.min(3, d.layer[s])], 1);
  const wires = paint.batch();
  wires.set(routed, total);

  const [dw, dh] = d.head.die;
  const ground = room(1);
  ground.box.set([0, 0, dw, dh]);
  putColour(ground.colour, 0, DIE, 1);
  const floor = paint.batch();
  floor.set(ground, 1);
  const macros = paint.batch();
  const found = paint.batch();

  return {
    find(cellsFound) {
      const m = cellsFound.length;
      const hits = room(m);
      cellsFound.forEach(([i, own], k) => {
        hits.box.set([d.x[i], d.y[i], d.w[i], d.h[i]], 4 * k);
        putColour(hits.colour, k, FOUND, own ? 1 : 0.45);
      });
      found.set(hits, m);
    },
    draw() {
      const { gl } = paint;
      paint.begin();
      gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      floor.draw();
      if (state.showCells) cells.draw();
      if (state.showWires) {
        const near = Math.min(1, Math.log2(Math.max(1, state.view.s / state.fit)) / 5);
        gl.blendColor(0, 0, 0, 0.07 + 0.15 * near);
        gl.blendFunc(gl.CONSTANT_ALPHA, gl.ONE);
        wires.draw(WIRE);
        gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      }
      const edge = 1 / state.view.s;
      const memories = room(2 * d.head.macros.length);
      d.head.macros.forEach(([i], k) => {
        memories.box.set([d.x[i], d.y[i], d.w[i], d.h[i]], 8 * k);
        memories.box.set([d.x[i] + edge, d.y[i] + edge, d.w[i] - 2 * edge, d.h[i] - 2 * edge], 8 * k + 4);
        putColour(memories.colour, 2 * k, EDGE, 1);
        putColour(memories.colour, 2 * k + 1, MACRO, 1);
      });
      macros.set(memories, 2 * d.head.macros.length);
      macros.draw();
      found.draw();
    },
  };
}

// ---- the lights, drawn every frame ----

// how many cycles a light takes to fade, about 0.4 s of them
const fadeCycles = () => Math.max(4, state.speed * 0.4);

// Each net's light follows from the cycle it last switched, eased over a few frames so that
// busy nets don't flicker
function makeLights(d) {
  const paint = painter($("lights"));
  const nets = d.head.nets;
  const last = new Int32Array(nets).fill(-1);
  const light = new Float32Array(nets);
  const blocks = d.head.blocks.map(([, colour]) => mix(hex(colour), WHITE, 0.2));
  const sram = blocks.length - 1;
  const pins = new Map();
  for (const [, , x, y, net] of d.head.pins) if (net >= 0) pins.set(net, [x, y]);
  const wires = paint.batch();
  const cells = paint.batch();
  let lit = room(1 << 15);
  const litCells = room(2 * nets);
  let seen = -1, held = 0;

  function run(from, to) {
    for (let cycle = from; cycle <= to; cycle++) {
      for (let i = d.flipStart[cycle]; i < d.flipStart[cycle + 1]; i++) last[d.flip[i]] = cycle;
    }
  }

  // Returns true when the lights start over from a fade before the cycle shown, after a jump
  // or for a longer fade.
  function follow() {
    const { cycle } = state;
    const span = Math.ceil(fadeCycles());
    const jumped = cycle < seen || cycle > seen + span || span > held;
    if (jumped) {
      last.fill(-1);
      run(Math.max(0, cycle - span), cycle);
      held = span;
    } else {
      run(seen + 1, cycle);
    }
    seen = cycle;
    return jumped;
  }

  // true while a light is still easing
  return function draw(dt) {
    const jumped = follow();
    const now = state.cycle + state.carry;
    const span = fadeCycles();
    const rise = 1 - Math.exp(-dt / 0.035);
    const fall = 1 - Math.exp(-dt / 0.07);
    let easing = false, w = 0, c = 0;
    for (let net = 0; net < nets; net++) {
      const age = last[net] < 0 ? span : now - last[net];
      const goal = age < span ? Math.fround((1 - age / span) ** 2) : 0;
      const was = light[net];
      if (goal === was) {
        if (!goal) continue;
      } else {
        const next = was + (goal - was) * (goal > was ? rise : fall);
        light[net] = jumped || Math.abs(goal - next) < 0.004 ? goal : next;
        easing ||= light[net] !== goal;
      }
      const a = light[net];
      if (a < 0.004) continue;
      const cell = d.driver[net];
      const block = cell === NONE ? -1 : d.block[cell];
      const colour = block < 0 ? WHITE : blocks[block];
      if (state.showWires || block < 0) {
        const from = d.segStart[net], to = d.segStart[net + 1];
        while (4 * (w + to - from) > lit.box.length) {
          const more = room(lit.box.length / 2);
          more.box.set(lit.box);
          more.colour.set(lit.colour);
          lit = more;
        }
        lit.box.set(d.seg.subarray(4 * from, 4 * to), 4 * w);
        for (let s = from; s < to; s++) putColour(lit.colour, w++, colour, 0.75 * a);
      }
      if (block >= 0) {
        litCells.box.set([d.x[cell], d.y[cell], d.w[cell], d.h[cell]], 4 * c);
        // a macro is washed so its label still shows
        if (block === sram) putColour(litCells.colour, c++, colour, 0.03 * a);
        else putColour(litCells.colour, c++, mix(colour, WHITE, 0.5 * a), a);
      }
      const pin = pins.get(net);
      if (pin) {
        const wide = Math.max(3 / state.view.s, 50), tall = Math.max(6 / state.view.s, 120);
        litCells.box.set([pin[0] - wide / 2, pin[1] - tall, wide, tall], 4 * c);
        putColour(litCells.colour, c++, WHITE, a);
      }
    }
    const { gl } = paint;
    paint.begin();
    wires.set(lit, w);
    cells.set(litCells, c);
    // a wide faint pass for the glow, then MAX so a busy block doesn't turn white
    gl.blendEquation(gl.FUNC_ADD);
    gl.blendColor(0, 0, 0, 0.05);
    gl.blendFunc(gl.CONSTANT_ALPHA, gl.ONE_MINUS_SRC_COLOR);
    wires.draw(3 / state.view.s);
    gl.blendEquation(gl.MAX);
    wires.draw(Math.max(WIRE, 0.7 / state.view.s));
    cells.draw();
    return easing;
  };
}

// ---- labels, pin names and the probed cell, above the lights ----

function drawOver() {
  const d = state.data;
  const c = overCtx;
  const { width, height, dpr } = state.size;
  const { s } = state.view;
  c.setTransform(dpr, 0, 0, dpr, 0, 0);
  c.clearRect(0, 0, width, height);
  c.fillStyle = LABEL;
  c.textAlign = "center";
  c.textBaseline = "middle";
  const fontSize = Math.min(15, s * 900);
  c.font = `${fontSize}px system-ui, sans-serif`;
  for (const [cell, name] of fontSize < 7 ? [] : d.head.macros) {
    const [sx, sy] = toScreen(d.x[cell] + d.w[cell] / 2, d.y[cell] + d.h[cell] / 2);
    const engine = name.match(/engine_(\d)/);
    const lines = engine ? ["program SRAM", "engine " + engine[1]] : ["data SRAM", "shared"];
    lines.forEach((line, i) => c.fillText(line, sx, sy + (i - 0.5) * fontSize * 1.35));
  }
  // master names once cells are big enough to hold them
  if (s * 189 > 26 && state.showCells) {
    c.font = `${Math.min(12, s * 60)}px ui-monospace, monospace`;
    c.fillStyle = "rgba(255,255,255,0.6)";
    for (let i = 0; i < d.head.cells; i++) {
      if (d.w[i] * s < 34 || d.block[i] === d.head.blocks.length - 1) continue;
      const [sx, sy] = toScreen(d.x[i] + d.w[i] / 2, d.y[i] + d.h[i] / 2);
      if (sx < -99 || sy < -99 || sx > width + 99 || sy > height + 99) continue;
      c.fillText(d.head.masters[d.master[i]].replace(/_\d+$/, ""), sx, sy);
    }
  }
  const tab = Math.max(3, s * 50), length = Math.max(5, s * 120);
  for (const [, label, x, y] of d.head.pins) {
    const [sx, sy] = toScreen(x, y);
    c.fillStyle = "rgba(170,178,192,0.45)";
    c.fillRect(sx - tab / 2, sy, tab, length);
    if (s * 192 <= 9) continue;
    c.save();
    c.translate(sx, sy + length + 4);
    c.rotate(Math.PI / 2);
    c.textAlign = "left";
    c.font = `${Math.min(11, s * 170)}px system-ui, sans-serif`;
    c.fillStyle = LABEL;
    c.fillText(label, 0, 0);
    c.restore();
  }
  // the probed cell and the nets it drives
  const cell = state.picked;
  if (cell >= 0) {
    c.strokeStyle = "#ffffff";
    c.lineWidth = 2;
    c.beginPath();
    for (const net of drivenBy(cell)) {
      for (let k = 4 * d.segStart[net]; k < 4 * d.segStart[net + 1]; k += 4) {
        c.moveTo(...toScreen(d.seg[k], d.seg[k + 1]));
        c.lineTo(...toScreen(d.seg[k + 2], d.seg[k + 3]));
      }
    }
    const [sx, sy] = toScreen(d.x[cell], d.y[cell] + d.h[cell]);
    c.rect(sx, sy, d.w[cell] * s, d.h[cell] * s);
    c.stroke();
  }
}

// nets are sorted by driver, so a cell's are one run
function drivenBy(cell) {
  const d = state.data;
  let lo = 0, hi = d.head.nets;
  while (lo < hi) {
    const mid = (lo + hi) >> 1;
    if (d.driver[mid] < cell) lo = mid + 1;
    else hi = mid;
  }
  const nets = [];
  for (let n = lo; n < d.head.nets && d.driver[n] === cell; n++) nets.push(n);
  return nets;
}

// ---- the side panel ----

function frameAt(frames, cycle) {
  for (const f of frames) if (f[0] <= cycle && cycle <= f[1]) return f;
  return null;
}

function hex2(n, width) {
  return n.toString(16).padStart(width, "0");
}

function printable(byte) {
  return byte >= 32 && byte < 127 ? `'${String.fromCharCode(byte)}'` : "";
}

function updatePanel() {
  const d = state.data;
  const h = d.head;
  const cycle = state.cycle;
  const shown = [cycle, state.playing, state.picked].join();
  if (state.shown === shown) return;
  state.shown = shown;
  $("s-cycle").textContent = `${cycle} / ${h.cycles - 1}`;
  $("s-time").textContent = `${(cycle / 48).toFixed(2)} us at 48 MHz`;
  const spi = frameAt(h.spi, cycle);
  $("s-host").textContent = spi ? spi[2].replace(/\b([0-9a-f]{4})\b/g, (w) => {
    const v = parseInt(w, 16);
    return spi[2].startsWith("write tx") && printable(v) ? printable(v) : w;
  }) : cycle < 10 ? "reset" : "idle";
  $("s-host").title = spi ? spi[2] : "";
  const pc = h.pc[cycle];
  $("s-pc").textContent = pc === null ? "x" : `${hex2(pc, 2)}  ${h.program[pc] || ""}`;
  const out0 = h.out0[cycle];
  $("s-out0").textContent = out0 === null ? "x" : String(out0);
  const frame = frameAt(h.uart, cycle);
  if (frame) {
    const bit = Math.floor((cycle - frame[0]) / h.bit);
    const where = bit === 0 ? "start bit" : bit === 9 ? "stop bit" : `bit ${bit - 1}`;
    $("s-uart").textContent = `${printable(frame[2])} 0x${hex2(frame[2], 2)}  ${where}`;
  } else {
    const sent = h.uart.filter((f) => f[1] < cycle).length;
    $("s-uart").textContent = sent ? `idle, ${sent} of ${h.uart.length} sent` : "idle";
  }
  const switched = d.flipStart[cycle + 1] - d.flipStart[cycle];
  $("s-nets").textContent = `${switched} switched`;
  document.querySelectorAll("#program li").forEach((li, i) => li.classList.toggle("at", i === pc));
  $("play").setAttribute("aria-label", state.playing ? "Pause" : "Play");
  $("play-icon").setAttribute("d", state.playing ? "M3 2h4v12H3zm6 0h4v12H9z" : "M4 2l10 6-10 6z");
  updateProbe();
}

function updateProbe() {
  const d = state.data;
  const el = $("probe");
  if (state.probed !== state.picked) probeSource();
  if (state.picked < 0) {
    el.textContent = "";
    return;
  }
  const cell = state.picked;
  const h = d.head;
  const macro = h.macros.find(([c]) => c === cell);
  const lines = [macro ? macro[1] : h.masters[d.master[cell]], h.blocks[d.block[cell]][0]];
  const nets = drivenBy(cell);
  let last = -1;
  for (let c = state.cycle; c >= 0 && last < 0; c--) {
    for (let i = d.flipStart[c]; i < d.flipStart[c + 1]; i++) {
      if (nets.includes(d.flip[i])) {
        last = c;
        break;
      }
    }
  }
  for (const net of nets.slice(0, 4)) lines.push("drives " + (h.names[net] || "net " + net));
  if (nets.length > 4) lines.push(`and ${nets.length - 4} more nets`);
  lines.push(last < 0 ? "not switched yet" : last === state.cycle ? "switched this cycle" : `last switched at cycle ${last}`);
  el.textContent = lines.join("\n");
  el.style.whiteSpace = "pre-wrap";
}

// ---- src lines ----

function sourceOf(cell) {
  const o = state.data.origin[cell];
  return o === NONE ? null : { text: state.data.head.sources[o & 0x7fff], own: !(o & 0x8000) };
}

// the line on GitHub at the commit the run hardened, for "src/engine.ml:123"
function permalink(text) {
  const m = text.match(/^(.+):(\d+)$/);
  const run = state.data.head.run;
  return m ? `${run.repo}/blob/${run.commit}/${m[1]}#L${m[2]}` : null;
}

// The picked cell's line, with a link to it and a button that lights its cells; built
// only when the pick changes, so the link stays put while the die plays.
function probeSource() {
  state.probed = state.picked;
  const el = $("probe-src");
  el.textContent = "";
  if (state.picked < 0) return;
  const source = sourceOf(state.picked);
  if (!source) {
    el.textContent = "no src line";
    return;
  }
  const url = permalink(source.text);
  el.append(document.createTextNode(source.own ? "from " : "near "));
  if (url) {
    const a = document.createElement("a");
    a.href = url;
    a.target = "_blank";
    a.rel = "noopener";
    a.textContent = source.text;
    el.append(a);
  } else {
    el.append(document.createTextNode(source.text + ", no line on the stack"));
  }
  const light = document.createElement("button");
  light.className = "light";
  light.textContent = "light its cells";
  light.onclick = () => {
    $("find").value = source.text;
    find(source.text);
  };
  el.append(light);
}

// The sources a query names: one line as src/engine.ml:123 or engine.ml:123, else every
// line of a file or module, as engine or host_fifo, else those that contain it.
function sourcesMatching(query) {
  const sources = state.data.head.sources;
  const all = sources.map((_, i) => i);
  const q = query.trim().toLowerCase().replace(/^src\//, "");
  if (!q) return [];
  const line = q.match(/^(.+?)(?:\.ml)?:(\d+)$/);
  if (line) return all.filter((i) => sources[i] === `src/${line[1]}.ml:${line[2]}`);
  const name = q.replace(/\.ml$/, "");
  const named = all.filter((i) => sources[i] === name || sources[i].startsWith(`src/${name}.ml:`));
  return named.length ? named : all.filter((i) => sources[i].includes(q));
}

function find(query) {
  const d = state.data;
  state.query = query.trim();
  const hits = new Set(sourcesMatching(query));
  const cells = [];
  for (let i = 0; hits.size && i < d.head.cells; i++) {
    const o = d.origin[i];
    if (o !== NONE && hits.has(o & 0x7fff)) cells.push([i, !(o & 0x8000)]);
  }
  const owned = cells.filter(([, own]) => own).length;
  base?.find(cells);
  const lines = hits.size === 1 ? "1 line" : `${hits.size} lines`;
  $("found").textContent = !state.query
    ? ""
    : hits.size
      ? `${cells.length.toLocaleString("en")} cells from ${lines}, ${owned.toLocaleString("en")} by a name of their own`
      : "no cell comes from that";
  moved();
}

function buildPanel() {
  const h = state.data.head;
  const program = $("program");
  h.program.forEach((line, i) => {
    const li = document.createElement("li");
    const addr = document.createElement("span");
    addr.textContent = hex2(i, 2);
    li.append(addr, document.createTextNode(line));
    program.append(li);
  });
  const counts = new Array(h.blocks.length).fill(0);
  for (let i = 0; i < h.cells; i++) counts[state.data.block[i]]++;
  const legend = $("legend");
  h.blocks.forEach(([name, colour], b) => {
    const li = document.createElement("li");
    const swatch = document.createElement("i");
    swatch.style.background = colour;
    const count = document.createElement("span");
    count.textContent = counts[b].toLocaleString("en");
    li.append(swatch, document.createTextNode(name), count);
    legend.append(li);
  });
  const list = $("lines");
  for (const source of h.sources || []) {
    const option = document.createElement("option");
    option.value = source;
    list.append(option);
  }
  $("find").disabled = !h.sources;
  const run = h.run.workflow_url;
  $("stamp").innerHTML = "";
  const link = document.createElement("a");
  link.href = run;
  link.textContent = "gds run " + run.split("/").pop();
  $("stamp").append(
    link,
    document.createTextNode(
      `, commit ${h.run.commit.slice(0, 7)}. ${h.cells.toLocaleString("en")} cells, ` +
        `${h.nets.toLocaleString("en")} nets, ${h.cycles.toLocaleString("en")} cycles.`,
    ),
  );
}

// ---- the scrubber ----

// loading and checking take 99% of the cycles, so each phase has a fixed share of the width
function phases() {
  const { spi, cycles } = state.data.head;
  const at = (what, fallback) => (spi.find((f) => f[2] === what) || [fallback])[0];
  const start = at("write control 0001", cycles - 1);
  const check = Math.min(start, at("write control 0010", start));
  return [
    { name: "load", from: 0, to: check, left: 0, right: 0.17 },
    { name: "the chip's check", from: check, to: start, left: 0.17, right: 0.34 },
    { name: "run", from: start, to: cycles - 1, left: 0.34, right: 1 },
  ];
}

function cycleToX(cycle) {
  const p = state.phases.find((q) => cycle <= q.to) || state.phases[2];
  return p.left + ((cycle - p.from) / Math.max(1, p.to - p.from)) * (p.right - p.left);
}

function xToTime(t) {
  const p = state.phases.find((q) => t <= q.right) || state.phases[2];
  return p.from + ((t - p.left) / (p.right - p.left)) * (p.to - p.from);
}
const xToCycle = (t) => Math.round(xToTime(t));

function drawScrub() {
  const d = state.data;
  const h = d.head;
  const { width, height } = scrub.getBoundingClientRect();
  const dpr = fitCanvas(scrub, width, height);
  const c = scrubCtx;
  const style = getComputedStyle(document.documentElement);
  const colour = (name) => style.getPropertyValue(name).trim();
  const text = colour("--fg"), muted = colour("--muted"), line = colour("--line"), accent = colour("--link");
  const x = (cycle) => cycleToX(cycle) * width;
  c.setTransform(dpr, 0, 0, dpr, 0, 0);
  c.clearRect(0, 0, width, height);
  c.font = "11px system-ui, sans-serif";
  c.textBaseline = "middle";
  c.textAlign = "left";

  for (const { name, left, right } of state.phases) {
    c.fillStyle = line;
    if (left) c.fillRect(Math.round(left * width), 0, 1, height);
    c.fillStyle = muted;
    if (c.measureText(name).width + 8 < (right - left) * width) c.fillText(name, left * width + 6, 7);
  }

  // nets switched each cycle, the busiest cycle of each pixel, on a square root scale
  const top = 16, lane = 24;
  c.fillStyle = muted;
  for (let px = 0; px < width; px++) {
    const from = Math.ceil(xToTime(px / width));
    const to = px + 1 < width ? Math.max(from + 1, Math.ceil(xToTime((px + 1) / width))) : h.cycles;
    let most = 0;
    for (let cycle = from; cycle < to && cycle < h.cycles; cycle++) {
      most = Math.max(most, d.flipStart[cycle + 1] - d.flipStart[cycle]);
    }
    const bar = Math.min(1, Math.sqrt(most / 1500)) * lane;
    c.fillRect(px, top + lane - bar, 1, bar);
  }

  // the host's SPI frames
  const spiY = top + lane + 4;
  for (const [a, b, what] of h.spi) {
    c.fillStyle = what.startsWith("write tx") ? accent : line;
    c.fillRect(x(a), spiY, Math.max(1, x(b) - x(a)), 6);
  }

  // OUT0, with the bytes it carries
  const outY = spiY + 14, high = 12;
  c.strokeStyle = text;
  c.lineWidth = 1;
  c.beginPath();
  for (let px = 0; px < width; px++) {
    const yv = h.out0[xToCycle(px / width)] === 1 ? outY : outY + high;
    if (px) c.lineTo(px, yv);
    else c.moveTo(px, yv);
  }
  c.stroke();
  c.fillStyle = text;
  c.textAlign = "center";
  for (const [a, b, byte] of h.uart) {
    const letter = byte === 32 ? "space" : String.fromCharCode(byte);
    if (x(b) - x(a) > c.measureText(letter).width) c.fillText(letter, (x(a) + x(b)) / 2, outY + high + 10);
  }
  c.textAlign = "left";
  c.fillStyle = muted;
  c.fillText("OUT0", 5, outY + high + 10);
  state.scrubDirty = false;
}

function scrubTo(clientX) {
  const r = scrub.getBoundingClientRect();
  setCycle(xToCycle(Math.min(1, Math.max(0, (clientX - r.left) / r.width))));
}

// ---- running ----

function setCycle(cycle) {
  state.cycle = Math.max(0, Math.min(state.data.head.cycles - 1, cycle));
  state.carry = 0;
  render();
}

let lastFrame = 0;
let pending = false;
function render() {
  if (pending) return;
  pending = true;
  requestAnimationFrame(frame);
}

function frame(now) {
  pending = false;
  if (!state.data) return;
  const dt = lastFrame ? Math.min(0.1, (now - lastFrame) / 1000) : 0;
  const end = state.data.head.cycles - 1;
  if (state.playing) {
    state.carry += dt * state.speed;
    const steps = Math.floor(state.carry);
    state.carry -= steps;
    state.cycle += steps;
    // round again from the program's start
    const { from } = state.phases[2];
    if (state.cycle > end) state.cycle = from + ((state.cycle - from) % (end + 1 - from));
  }
  if (state.baseDirty) base?.draw();
  if (state.overDirty) drawOver();
  if (state.scrubDirty) drawScrub();
  state.baseDirty = state.overDirty = false;
  const easing = live ? live(dt) : false;
  const at = cycleToX(Math.min(end, state.cycle + state.carry));
  $("playhead").style.transform = `translateX(${at * scrub.clientWidth}px)`;
  updatePanel();
  writeHash();
  lastFrame = state.playing || easing ? now : 0;
  if (state.playing || easing) render();
}

function play(on) {
  state.playing = on;
  state.carry = 0;
  if (on && state.cycle >= state.data.head.cycles - 1) state.cycle = state.phases[2].from;
  lastFrame = 0;
  render();
}

// the cycle and view in the address, so a moment can be linked, once they settle
let hashTimer = 0;
function writeHash() {
  clearTimeout(hashTimer);
  if (!state.playing) hashTimer = setTimeout(putHash, 250);
}

function putHash() {
  if (state.playing) return;
  const { cx, cy, s } = state.view;
  const zoom = s / state.fit;
  let hash = `cycle=${state.cycle}`;
  if (zoom > 1.01) hash += `&zoom=${zoom.toFixed(2)}&x=${Math.round(cx)}&y=${Math.round(cy)}`;
  if (state.picked >= 0) hash += `&pick=${state.picked}`;
  if (state.query) hash += `&find=${encodeURIComponent(state.query)}`;
  if (location.hash.slice(1) !== hash) history.replaceState(null, "", "#" + hash);
}

function readHash() {
  const params = new URLSearchParams(location.hash.slice(1));
  if (params.has("theme")) document.documentElement.dataset.theme = params.get("theme");
  if (params.has("cycle")) state.cycle = Math.max(0, Math.min(state.data.head.cycles - 1, +params.get("cycle")));
  if (params.has("zoom")) {
    state.view.s = state.fit * +params.get("zoom");
    if (params.has("x")) state.view.cx = +params.get("x");
    if (params.has("y")) state.view.cy = +params.get("y");
  }
  if (params.has("pick")) state.picked = +params.get("pick");
  return params;
}

// ---- input ----

function zoomAt(factor, clientX, clientY) {
  const [wx, wy] = toDie(clientX, clientY);
  const s = Math.min(state.fit * 400, Math.max(state.fit * 0.8, state.view.s * factor));
  const r = canvas.getBoundingClientRect();
  state.view = {
    s,
    cx: wx - (clientX - r.left - r.width / 2) / s,
    cy: wy + (clientY - r.top - r.height / 2) / s,
  };
  moved();
  rehover();
}

function zoomCentre(factor) {
  const r = canvas.getBoundingClientRect();
  zoomAt(factor, r.left + r.width / 2, r.top + r.height / 2);
}

function cellAt(clientX, clientY) {
  const d = state.data;
  const [wx, wy] = toDie(clientX, clientY);
  // a pixel's slack around thin cells
  const slack = 2 / state.view.s;
  let best = -1, area = Infinity;
  for (let i = 0; i < d.head.cells; i++) {
    if (wx >= d.x[i] - slack && wx <= d.x[i] + d.w[i] + slack && wy >= d.y[i] - slack && wy <= d.y[i] + d.h[i] + slack) {
      const a = d.w[i] * d.h[i];
      if (a < area) {
        best = i;
        area = a;
      }
    }
  }
  return best;
}

function pick(clientX, clientY) {
  state.picked = cellAt(clientX, clientY);
  state.overDirty = true;
  render();
}

// a mouse over a cell names it and its line, at most once a frame
let pointer = null;
let tipFrame = 0;
function hover(e) {
  pointer = e;
  if (!tipFrame) tipFrame = requestAnimationFrame(showTip);
}

function unhover() {
  cancelAnimationFrame(tipFrame);
  tipFrame = 0;
  pointer = null;
  $("tip").hidden = true;
}

// a zoom moves the die under a still mouse
function rehover() {
  if (pointer) hover(pointer);
}

function showTip() {
  tipFrame = 0;
  const e = pointer;
  const tip = $("tip");
  const cell = e && e.pointerType === "mouse" && !e.buttons ? cellAt(e.clientX, e.clientY) : -1;
  if (cell < 0) {
    tip.hidden = true;
    return;
  }
  const h = state.data.head;
  const macro = h.macros.find(([c]) => c === cell);
  const source = sourceOf(cell);
  tip.textContent =
    (macro ? macro[1] : h.masters[state.data.master[cell]]) +
    "\n" +
    (source ? (source.own ? "" : "near ") + source.text : "no src line");
  tip.hidden = false;
  const r = canvas.getBoundingClientRect();
  let x = e.clientX - r.left + 14;
  let y = e.clientY - r.top + 14;
  if (x + tip.offsetWidth > r.width - 4) x = e.clientX - r.left - tip.offsetWidth - 10;
  if (y + tip.offsetHeight > r.height - 4) y = e.clientY - r.top - tip.offsetHeight - 10;
  tip.style.transform = `translate(${Math.max(4, x)}px, ${Math.max(4, y)}px)`;
}

function wireInput() {
  const pointers = new Map();
  let dragged = false;
  let pinch = null;
  stage.addEventListener("pointerdown", (e) => {
    if (e.target.closest("button")) return;
    stage.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId, [e.clientX, e.clientY]);
    dragged = false;
    if (pointers.size === 2) {
      const [a, b] = [...pointers.values()];
      pinch = Math.hypot(a[0] - b[0], a[1] - b[1]);
    }
    stage.classList.add("dragging");
  });
  stage.addEventListener("pointermove", (e) => {
    const last = pointers.get(e.pointerId);
    if (!last) return;
    const dx = e.clientX - last[0];
    const dy = e.clientY - last[1];
    pointers.set(e.pointerId, [e.clientX, e.clientY]);
    if (pointers.size === 2) {
      const [a, b] = [...pointers.values()];
      const distance = Math.hypot(a[0] - b[0], a[1] - b[1]);
      if (pinch) zoomAt(distance / pinch, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2);
      pinch = distance;
      dragged = true;
      return;
    }
    if (Math.abs(dx) + Math.abs(dy) > 0) {
      if (Math.abs(dx) + Math.abs(dy) > 2) dragged = true;
      state.view.cx -= dx / state.view.s;
      state.view.cy += dy / state.view.s;
      moved();
    }
  });
  stage.addEventListener("pointermove", hover);
  stage.addEventListener("pointerleave", unhover);
  const up = (e) => {
    if (pointers.size === 1 && !dragged) pick(e.clientX, e.clientY);
    pointers.delete(e.pointerId);
    if (pointers.size < 2) pinch = null;
    if (!pointers.size) stage.classList.remove("dragging");
  };
  stage.addEventListener("pointerup", up);
  stage.addEventListener("pointercancel", (e) => {
    pointers.delete(e.pointerId);
    stage.classList.remove("dragging");
  });
  stage.addEventListener(
    "wheel",
    (e) => {
      e.preventDefault();
      zoomAt(Math.exp(-e.deltaY * (e.deltaMode ? 0.05 : 0.0015)), e.clientX, e.clientY);
    },
    { passive: false },
  );

  let scrubbing = false;
  scrub.addEventListener("pointerdown", (e) => {
    scrubbing = true;
    scrub.setPointerCapture(e.pointerId);
    state.playing = false;
    scrubTo(e.clientX);
  });
  scrub.addEventListener("pointermove", (e) => scrubbing && scrubTo(e.clientX));
  scrub.addEventListener("pointerup", () => (scrubbing = false));

  $("play").onclick = () => play(!state.playing);
  $("step").onclick = () => {
    state.playing = false;
    setCycle(state.cycle + 1);
  };
  $("back").onclick = () => {
    state.playing = false;
    setCycle(state.cycle - 1);
  };
  $("first").onclick = () => {
    state.playing = false;
    setCycle(0);
  };
  $("speed").onchange = (e) => {
    state.speed = +e.target.value;
    render();
  };
  $("zoom-in").onclick = () => zoomCentre(1.6);
  $("zoom-out").onclick = () => zoomCentre(1 / 1.6);
  $("zoom-fit").onclick = () => {
    fitView();
    render();
  };
  $("show-wires").onchange = (e) => {
    state.showWires = e.target.checked;
    moved();
  };
  $("show-cells").onchange = (e) => {
    state.showCells = e.target.checked;
    moved();
  };
  $("find").addEventListener("input", (e) => find(e.target.value));
  $("find").addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      e.target.value = "";
      find("");
    }
  });
  new MutationObserver(retheme).observe(document.documentElement, { attributeFilter: ["data-theme"] });
  matchMedia("(prefers-color-scheme: dark)").addEventListener("change", retheme);

  // visual6502's keys: z and x zoom, n steps
  document.addEventListener("keydown", (e) => {
    if (e.target.closest("select, input") || e.metaKey || e.ctrlKey || e.altKey) return;
    if (e.key === " " && e.target.closest("button, a, label, summary")) return;
    const step = e.shiftKey ? 16 : 1;
    const keys = {
      " ": () => play(!state.playing),
      ArrowRight: () => setCycle(state.cycle + step),
      n: () => setCycle(state.cycle + step),
      ArrowLeft: () => setCycle(state.cycle - step),
      Home: () => setCycle(0),
      End: () => setCycle(state.data.head.cycles - 1),
      z: () => zoomCentre(1.25),
      x: () => zoomCentre(0.8),
      "0": () => {
        fitView();
        render();
        rehover();
      },
    };
    const action = keys[e.key];
    if (!action) return;
    e.preventDefault();
    if (e.key !== " " && e.key !== "z" && e.key !== "x" && e.key !== "0") state.playing = false;
    action();
  });

  new ResizeObserver(() => {
    const zoom = state.view.s / state.fit;
    const { cx, cy } = state.view;
    measure();
    fitView();
    if (zoom > 1.01) state.view = { cx, cy, s: state.fit * zoom };
    state.scrubDirty = true;
    render();
  }).observe(stage);
}

function retheme() {
  state.scrubDirty = true;
  render();
}

// the browser can take a WebGL context away, and gives back an empty one
function keepContexts() {
  for (const c of [canvas, $("lights")]) {
    c.addEventListener("webglcontextlost", (e) => {
      e.preventDefault();
      if (c === canvas) base = null;
      else live = null;
    });
    c.addEventListener("webglcontextrestored", () => {
      if (c === canvas) {
        base = makeBase(state.data);
        find(state.query);
      } else {
        live = makeLights(state.data);
      }
      moved();
    });
  }
}

async function main() {
  let data;
  try {
    data = await load("die.bin");
  } catch (error) {
    $("loading").textContent = "Could not load die.bin: " + error.message;
    return;
  }
  state.data = data;
  state.phases = phases();
  try {
    base = makeBase(data);
    live = makeLights(data);
    keepContexts();
  } catch (error) {
    $("loading").textContent = "Could not draw the die: " + error.message;
    return;
  }
  measure();
  fitView();
  const params = readHash();
  buildPanel();
  if (params.has("find") && data.head.sources) {
    $("find").value = params.get("find");
    find(params.get("find"));
  }
  wireInput();
  $("loading").remove();
  // a first visit starts as the host starts the engine, after the chip's check
  if (!params.has("cycle")) {
    state.cycle = state.phases[2].from;
  }
  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (params.has("play") || (!params.has("cycle") && !still)) play(true);
  else render();
}

main();
