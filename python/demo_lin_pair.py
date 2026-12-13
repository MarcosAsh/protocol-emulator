# SPDX-License-Identifier: Apache-2.0
# Both engines share IO5, pulled up on the carrier. Analyser A sees it on D7.
# outside: analyser=A ms=2000 files=python/demo_lin.py decode=-P uart:rx=D7:baudrate=19200,lin -A lin=data:control

import bench
import bench_firmware
import demo_lin
import protocol_emulator as pe

PID = demo_lin.WORDS[1]
DATA = [0x4C, 0x49, 0x4E]
REPLY = DATA + [0x45]


def lines():
    return (demo_lin.lines(PID) + ["lin-1: Data: 0x%02X" % b for b in DATA]
            + ["lin-1: Checksum: 0x%02X" % REPLY[-1]])


def run(transfer, pause_ms, log=print, pid=PID):
    host = pe.Host(transfer)
    bench.load(host, bench_firmware.LIN)
    bench.load(host, bench_firmware.LIN_RESPONDER, engine=1)
    host.push([demo_lin.HALF, (PID << 8) | 0x55] + REPLY)
    host.select(0)
    host.push([demo_lin.HALF, len(DATA), pid])
    host.start_all()
    pause_ms(6)
    master = host.status()
    reply = host.pop(master["rx_level"])
    log("reply " + bench.hexs(reply))
    master_ok = not master["irq"] and not bench.faults(host)
    host.select(1)
    responder = host.status()
    log("responder irq %d" % responder["irq"])
    if not master_ok or bench.faults(host) or not responder["halted"]:
        return False
    if pid != PID:
        return responder["irq"] and not reply
    return not responder["irq"] and reply == REPLY


if __name__ == "__main__":
    import time

    import pico_board

    log = bench.Log()
    spi = pico_board.PicoSpi()
    time.sleep_ms(bench.START_MS)
    bench.report(lambda: run(spi.transfer, time.sleep_ms, log), log)
