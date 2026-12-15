# The other identifier from test/test_outside.py, using the same responder.
# outside: analyser=A ms=2000 files=python/demo_lin_pair.py python/demo_lin.py decode=-P uart:rx=D7:baudrate=19200,lin -A lin=data:control
import time
import bench
import pico_board
import demo_lin_pair
log = bench.Log()
spi = pico_board.PicoSpi()
time.sleep_ms(bench.START_MS)
bench.report(lambda: demo_lin_pair.run(spi.transfer, time.sleep_ms, log, pid=0xFB), log)
