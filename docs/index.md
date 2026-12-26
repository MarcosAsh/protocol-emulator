# protocol-emulator

This is a small chip that bit-bangs protocols from firmware, and it won't start any firmware
whose timing it can't prove. It's written in Hardcaml for Jane Street's protocol emulator
ASIC competition and built on IHP CMOS5L through Tiny Tapeout, in 8 x 4 tiles at 48 MHz.

<p class="start">
  <a href="playground/">Try the playground</a>
  <a href="getting-started.html">Write your own program</a>
  <a href="writeup.pdf">Read the write-up</a>
</p>

<figure class="die-clip">
  <video controls muted loop playsinline poster="_static/die.jpg" width="1272" height="532" aria-label="The chip's layout, its wires lighting up as they switch">
    <source src="_static/die.mp4" type="video/mp4">
  </video>
  <figcaption>The final layout sending a letter over UART, slowed down. Each light is a wire that switched. <a href="die/">Open the live die</a>.</figcaption>
</figure>

I tried 14 protocols it wasn't built for on one frozen FPGA build. Eleven passed the first time
and two more on a rerun with the same firmware. LIN sent its header, but nothing on the bench
could answer it. [See all 14](flexibility.md).

<div class="uart-demo">
  <p>This UART sends one bit every 16 cycles. The loop uses four. How much delay can you add?</p>
  <div class="uart-pair">
    <a href="playground/?delay=12"><code>out pins, 1 <b>[12]</b></code><span>Accepted with zero slack</span></a>
    <a href="playground/?delay=13"><code>out pins, 1 <b>[13]</b></code><span>Refused. Try loading it anyway</span></a>
  </div>
  <small>Open either example in the playground to run the timing check. <a href="playground/board.html">Predict the FPGA result</a> (3,735 cases).</small>
</div>

<div class="watch">
  <a href="https://youtu.be/0gLVKmCeBdY"><img src="_static/video.jpg" width="800" height="450" alt="Video thumbnail: One tick too late"></a>
  <div>
    <p><a href="https://youtu.be/0gLVKmCeBdY">Watch the demo on YouTube (7 min)</a></p>
    <p>How the chip refuses late firmware, then runs protocols on the FPGA.</p>
  </div>
</div>

## How it works

Two small cores drive the pins from firmware, much like the RP2040's PIO. The difference is
time. Each core has a 24-bit clock, a deadline register `t` and a period `p`. `wait t+`
releases on the exact cycle of the deadline and moves it on by one period, so a frame never
drifts. A UART bit or an I2C hold time is a deadline written in the program, not a count of
instructions you hope adds up.

Each program comes with a certificate, a table of timing bounds with a row per word. A small
kernel checks the certificate and refuses anything it can't check. The kernel is proved
against the RTL. If it accepts a program, that program never misses a deadline on the chip,
under the assumptions in [What is not proved](verification.md#what-is-not-proved). The chip
runs that check itself. Before a start it steps through the program against its certificate
and refuses the start if a word fails. If a deadline is ever missed anyway, the engine lets
go of its pins and halts, and that's proved too.

Start with [Getting started](getting-started.md), or paste firmware into the playground.

![From firmware to silicon](chain.svg)

## What has been shown

<style>
  .stats { list-style: none; padding: 0; margin: 0 0 4px; }
  .stats li { display: inline; }
  .stats li + li::before { content: " \00b7\00a0"; color: var(--pst-color-text-muted); }
  .stats span::before { content: " "; }
</style>
<ul class="stats" id="stats" hidden></ul>
<p id="tally" hidden><a href="results/"></a></p>
<script>
  (() => {
    const stats = document.getElementById("stats");
    const stat = (value, label) => {
      const li = document.createElement("li");
      const b = document.createElement("b");
      const span = document.createElement("span");
      b.textContent = value;
      span.textContent = label;
      li.append(b, span);
      stats.append(li);
      stats.hidden = false;
    };
    const text = (path) => fetch(path).then((r) => r.ok ? r.text() : "").catch(() => "");
    const page = (path) => text(path).then((t) => new DOMParser().parseFromString(t, "text/html"));
    const results = page("results/").then((d) => {
      const tally = d.getElementById("tally");
      return tally ? tally.textContent.replace(/\.$/, "") : "";
    });
    Promise.all([text("info.yaml"), results]).then(([yaml, tally]) => {
      const hz = /^\s*clock_hz:\s*(\d+)/m.exec(yaml);
      const tiles = /^\s*tiles:\s*"?(\d+x\d+)/m.exec(yaml);
      const viewer = document.getElementById("viewer");
      const pdk = viewer ? new URL(viewer.href).searchParams.get("pdk") || "" : "";
      if (hz) stat(Number(hz[1]) / 1e6, "MHz clock");
      if (tiles) stat(tiles[1], "tiles, IHP " + pdk.replace(/^ihp-sg13/, ""));
      if (tally) {
        const p = document.getElementById("tally");
        p.firstChild.textContent = tally;
        p.hidden = false;
      }
    });
  })();
</script>

<figure class="bench-photo">
  <a href="_static/bench.jpg">
    <img src="_static/bench.jpg" width="998" height="1331" loading="lazy"
         alt="Two purple carrier boards. The one at the back holds the Icepi Zero and two Raspberry Pi Picos.">
  </a>
  <figcaption>A spare <a href="hardware.html#bench">carrier board</a> in front of the working bench.</figcaption>
</figure>

- One theorem covers every program: if the kernel accepts it, it never misses a deadline
  ([Verification](verification.md)).
- A public random beacon drew six of the 14 protocols and I sealed the other eight in
  advance. In a [later run](flexibility.md#a-lin-reply-on-the-same-fpga) on the same
  bitstream, the second engine answered the LIN header. [Flexibility](flexibility.md) lists
  the timing limits and the assumptions I made.
- That build also passed [24 exchanges](flexibility.md#twenty-four-invented-exchanges)
  that one AI model invented. Another wrote the firmware for each from its spec and a
  worked example. I ran both models, so it isn't an outside test.
- The 8 x 4 chip's RTL runs on an Icepi Zero FPGA, where `test/board/` holds 42 recorded
  runs. Nothing has run on silicon yet ([Hardware](hardware.md)).
- You can send a job to that board yourself by opening an issue
  ([How the remote lab works](lab.md)).

## Elsewhere on the site

<ul>
<li><a href="writeup.pdf">Write-up</a>: the whole entry in 14 pages, as a PDF.</li>
<li><a href="playground/">Firmware timing playground</a>: the assembler, the timing analyser and the kernel, compiled to JavaScript with js_of_ocaml.</li>
<li><a href="die/">Live die</a>: the hardened die, cells and wires lit as they switch.</li>
<li><a href="results/">Results</a>: the claims CI checks, the job that checks each, and its last run on main.</li>
<li><a href="corpus/">Protocol corpus</a>: each protocol's limits, firmware, certificate and board runs, failures included.</li>
<li><a id="viewer" href="https://gds-viewer.tinytapeout.com/?pdk=ihp-sg13cmos5l&amp;model=https%3A%2F%2Fmarcosash.github.io%2Fprotocol-emulator%2Ftinytapeout.oas">3D viewer</a>: the last green gds run on main in Tiny Tapeout's GDS viewer, also as <a href="tinytapeout.gds">GDS</a> and <a href="tinytapeout.oas">OASIS</a>, and its <a href="gds_render.png">render</a>.</li>
</ul>

```{toctree}
:hidden:
:caption: Start
:maxdepth: 1

getting-started
```

```{toctree}
:hidden:
:caption: Try it
:maxdepth: 1

Playground <playground/index>
playground/board
playground/lab
die/index
```

```{toctree}
:hidden:
:caption: Design
:maxdepth: 1

architecture
datasheet
comparison
protocols
hardware
```

```{toctree}
:hidden:
:caption: Evidence
:maxdepth: 1

verification
flexibility
results/index
corpus/index
ai-use
```
