# SPDX-License-Identifier: Apache-2.0
"""Low speed USB with SET_ADDRESS in firmware. The recorded demo uses usb_board.load."""

import demo_usb
import usb_board
import usb_live_firmware as firmware


class Board(usb_board.Board):
    def __init__(self, descriptors, restart):
        self.restart = restart
        super().__init__(descriptors)

    def reset(self):
        super().reset()
        self.reload = None
        self.restart()

    def _setup(self, b):
        if self.words[-1]:  # bad CRC
            return
        self.new_address = None
        if b[1] == 5 and (b[0] or b[2] >= 128 or any(b[3:])):
            return
        super()._setup(b)

    def _queue(self, endpoint, pid, payload):
        super()._queue(endpoint, pid, payload)
        address = self.address
        if endpoint == 0 and self.new_address is not None:
            address = self.new_address
        self.replies[-1].append(firmware.TOKENS[address])

    def _acked(self, endpoint):
        super()._acked(endpoint)
        # The core took the new address on the ACK.
        self.reload = None


def start(host, program, certificate, clock_hz=48_000_000):
    """Run the device on engine 0 and the demo's UART logger on engine 1."""
    size = len(firmware.CERTIFICATE) + len(certificate)
    if size > 512:
        raise ValueError("the certificates need %d words, only 512 fit" % size)

    def load():
        for engine in (0, 1):
            host.select(engine)
            host.stop()
            host.flush()
        # Both certificates must land before either engine starts.
        host.load_data(firmware.CERTIFICATE)
        host.configure(demo_usb.LOGGER)
        host.load(program)
        host.certify(certificate, base=len(firmware.CERTIFICATE), loaded=4, floor=True)
        host.push([(clock_hz + demo_usb.BAUD // 2) // demo_usb.BAUD])
        host.start()
        host.select(0)
        host.configure(firmware.CONFIG)
        host.load(firmware.WORDS)
        host.check(loaded=firmware.BIT_PERIOD, single_edge=True)

    def restart():
        # A chip reset loses the program. A USB bus reset just starts it at zero.
        if host.status()["halted"]:
            load()
        else:
            host.stop()
            host.flush()
        host.push([firmware.BIT_PERIOD])
        host.start()

    def log(report):
        if report[0] == 1 and report[2]:
            host.select(1)
            host.push([demo_usb.CHARS[report[2]]])
            host.select(0)

    host.select(0)
    host.stop()
    return Board(demo_usb.DESCRIPTORS, restart), log


def run(reports=(), say=print):
    """Serve on Pico A. With no reports the device enumerates and stays idle."""
    host, bus_reset, attach, replug = demo_usb.pico_a()
    board, log = start(host, demo_usb.words("uart_tx_host_rate"),
                       demo_usb.words("uart_tx_host_rate.cert"))
    demo_usb.serve(host, board, list(reports), bus_reset, log, say, attach, replug)
