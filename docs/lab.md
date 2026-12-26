# How the remote lab works

Open a GitHub issue with a waveform and the bench runs it. The bench is an Icepi Zero FPGA
(ECP5) on my desk, running the chip's RTL at 48 MHz. No silicon exists yet. A worker on the
PC next to it picks up the issue, runs the job and answers there.

A job is a WaveDrom diagram and the frames to send. It's compiled to a table for an
interpreter the kernel certified once, so the chip runs that one certified program and your
job only brings data words. A diagram that can't meet its timing is refused before it reaches
the board, and the refusal names the limit.

A job can also be firmware with its certificate, like `test/lab/blink_out3.job.json`. It runs
only if the kernel accepts the firmware and the chip's load check accepts the certificate.

## Sending a job

1. On the [lab page](https://marcosash.github.io/protocol-emulator/playground/lab.html),
   write the diagram and give the frames (a line of bits per frame, first bit sent first),
   or paste a firmware job file. Set the decode to `none` or to a sigrok decoder with its
   options, like `uart:baudrate=115200` or `spi:clk=OUT2:mosi=OUT0`. The lab allows 17
   decoders, with uart, spi, i2c, can, ps2, dali, ir_nec and rgb_led_ws281x among them.
2. Press Check. Your browser runs the same check as the bench and shows the certificate or
   the refusal.
3. Press "Send to the bench". It opens the issue form with the job filled in and the `lab`
   label set. The button is off for a job too long for a link (7,000 characters), so copy
   that one into an
   [empty form](https://github.com/MarcosAsh/protocol-emulator/issues/new?template=lab.yml).

This is the job from [issue #2](https://github.com/MarcosAsh/protocol-emulator/issues/2), two
UART bytes at 1.846 Mbaud, 26 cycles a bit at 48 MHz:

```json
{
 "lab": 1,
 "diagram": "{ \"signal\": [\n    { \"name\": \"tx\", \"wave\": \"10========1\", \"data\": [\"b0\", \"b1\", \"b2\", \"b3\", \"b4\", \"b5\", \"b6\", \"b7\"] }\n  ],\n  \"head\": { \"text\": \"UART 8N1, 1.846 Mbaud\" },\n  \"table\": { \"cycles\": 26 }\n}\n",
 "frames": "11000101\n00111010",
 "decode": "uart:1846154"
}
```

## What happens to it

The worker checks for open `lab` issues every 10 minutes. It waits while Tiny Tapeout CI or
a game has the PC, or another run has the board, so an answer can take hours.

The bench takes a job if every pin it can drive is one of OUT0 to OUT3, an analyser sees at
least one of them, the job reads nothing, and all the host's words fit the transmit FIFO
before the start. A diagram that needs more than 400,000 cycles runs on the model, which stops
there. The lab doesn't take a firmware job that asks for more. Analyser A captures OUT0 and
OUT2 and analyser B captures OUT3, each at 24 MS/s in a pass of its own. No analyser sees
OUT1 directly, as it goes to the CAN transceiver. sigrok decodes the capture, and a long decode is cut
in the answer and kept whole in `decode.txt`. Other jobs run on the model of the core. Each
answer says which it was: captured on the bench, rehearsed on the RTL in cocotb, or simulated
on the model.

The answer is one comment with the verdict, the sealed `result.json` and a link to the run's
files on the `bench-runs` branch. Then the issue gets the `lab-done` label and is closed.
Refusals get the same.

## Limits

Each person gets 3 bench runs an hour, 10 a day and 30 jobs an hour, and the lab as a whole
takes 30 bench runs an hour. A job over its limit gets a comment saying when it will run, and
the issue stays open.

Everything in the issue is public. The worker reads the first `json` block and treats it as
data.

## Checking an answer

Enter the issue number under "Already submitted?" on the lab page to fetch the answer. You can
also open a result folder's `result.json`, or every file in the folder, and the page checks
each file against the hashes in `result.json`.
