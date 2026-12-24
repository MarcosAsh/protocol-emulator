// A line for whoever opens the console, a waveform in the footer, and a camel.
document.addEventListener("DOMContentLoaded", () => {
  console.log('%c# let () = print_endline "every edge on time";;', "font-family: monospace");

  // 8N1, least significant bit first, one byte per character
  const bits = [..."on time"].flatMap((c) => {
    const b = c.charCodeAt(0);
    return [0, ...Array.from({ length: 8 }, (_, i) => (b >> i) & 1), 1];
  });
  const footer = document.querySelector("footer.bd-footer-content, .bd-footer-content");
  if (footer) {
    const w = 3;
    let d = "M0 1";
    bits.forEach((b, i) => { d += ` V${b ? 1 : 9} H${(i + 1) * w}`; });
    const ns = "http://www.w3.org/2000/svg";
    const svg = document.createElementNS(ns, "svg");
    svg.id = "on-time";
    svg.setAttribute("width", bits.length * w);
    svg.setAttribute("height", 10);
    const path = document.createElementNS(ns, "path");
    path.setAttribute("d", d);
    path.setAttribute("fill", "none");
    path.setAttribute("stroke", "currentColor");
    svg.append(path);
    footer.append(svg);
  }

  const clip = document.querySelector(".die-clip video");
  if (clip && !matchMedia("(prefers-reduced-motion: reduce)").matches) clip.play().catch(() => {});

  let typed = "";
  document.addEventListener("keydown", (e) => {
    if (e.target.closest("input, textarea, [contenteditable]")) return;
    typed = (typed + e.key).slice(-5);
    if (typed !== "ocaml" || document.getElementById("camel")) return;
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const camel = document.createElement("div");
    camel.id = "camel";
    camel.textContent = "\u{1F42A}";
    document.body.append(camel);
    camel.addEventListener("animationend", () => camel.remove());
  });
});
