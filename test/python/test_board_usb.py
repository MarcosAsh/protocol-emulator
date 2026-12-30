# SPDX-License-Identifier: Apache-2.0
# Tests python/usb_board.py's Board alone (words from the core in, replies out) and
# demo/usb_fs_*.py's verdicts.
import sys

sys.path[:0] = sys.argv[1:3]
import usb_board  # noqa: E402
import usb_fs_check  # noqa: E402
import usb_fs_chip  # noqa: E402
import usb_live  # noqa: E402

DESCRIPTORS = {1: [18] + [0] * 17, 2: [9] * 9, 0x22: [0] * 8}
SET_CONFIGURATION = [0x00, 9, 1, 0, 0, 0, 0, 0]


def setup(board, request, error=0):
    """Feeds a SETUP's eight bytes the way the core pushes them (bit reversed), plus its CRC words."""
    data = request + [0, 0, 0, error]
    board.feed(usb_board.TAG_DATA0)
    for i in range(0, 12, 2):
        board.feed(usb_board._REVERSED[data[i]] << 8 | usb_board._REVERSED[data[i + 1]])


def acknowledge(board):
    """The host takes every queued reply and acknowledges it."""
    while board.replies:
        board.replies.pop(0)
        board.feed(usb_board.TAG_ACK)


def report_pid(board, key):
    board.report([0, 0, key, 0, 0, 0, 0, 0])
    pid = board.replies[0][0] >> 8
    acknowledge(board)
    return pid


def test_set_configuration_resets_the_report_toggle():
    """USB 2.0 9.4.5: SET_CONFIGURATION puts an interrupt endpoint back on DATA0, with no
    bus reset in between."""
    board = usb_board.Board(DESCRIPTORS)
    setup(board, SET_CONFIGURATION)
    acknowledge(board)
    assert report_pid(board, 4) == usb_board.DATA0
    setup(board, SET_CONFIGURATION)
    acknowledge(board)
    assert report_pid(board, 5) == usb_board.DATA0
    assert report_pid(board, 6) == usb_board.DATA1


def test_a_lost_ack():
    """The core drops data the host did not ACK. An IN gets the same packet again, but a
    status packet says the host has it all, and nothing of it may answer the next SETUP."""
    get_device = [0x80, 6, 0, 1, 0, 0, 18, 0]
    for board in (usb_board.Board(DESCRIPTORS), usb_live.Board(DESCRIPTORS, lambda: None)):
        setup(board, get_device)
        first = board.replies.pop(0)
        board.feed(usb_board.TAG_DROPPED)
        assert board.replies == [first]
        for _ in range(2):
            board.replies.pop(0)
            board.feed(usb_board.TAG_ACK)
        board.replies.pop(0)
        for word in (usb_board.TAG_DROPPED, usb_board.TAG_DATA1, 0, 0):
            board.feed(word)
        assert not board.replies and not board.queued
        setup(board, get_device)
        assert board.replies == [first]


class FakeHost:
    """Status and rx reads from `rounds`, a list of words for each round of service."""

    def __init__(self, rounds):
        self.rounds = rounds
        self.pushed = []

    def drain_quiet(self, words, quiet, limit):
        words += self.rounds.pop(0)
        return 0

    def push(self, words):
        self.pushed.append(words)


def test_a_lost_ack_and_a_late_status_packet():
    """The core pushes the status packet some 30 us after it dropped the reply."""
    board = usb_board.Board(DESCRIPTORS)
    board.reload = None
    setup(board, [0x80, 6, 0, 1, 0, 0, 8, 0])
    board.replies.pop(0)
    host = FakeHost([[usb_board.TAG_DROPPED], [usb_board.TAG_DATA1, 0, 0], []])
    while host.rounds:
        usb_board.service(host, board)
    assert host.pushed == []


def test_address_on_status_ack():
    restarts = []
    board = usb_live.Board(DESCRIPTORS, lambda: restarts.append(0))
    for address in range(127, -1, -1):
        old = board.address
        setup(board, [0, 5, address, 0, 0, 0, 0, 0])
        token = usb_live.firmware.TOKENS[address]
        status = board.replies.pop()
        assert status == usb_board.reply(0, usb_board.DATA1, []) + [token]
        board.feed(usb_board.TAG_DROPPED)
        assert board.address == old and board.reload is None
        assert board.replies == [status]
        acknowledge(board)
        assert board.address == address and board.reload is None
        board.report([0] * 8)
        assert board.replies[0][-1] == token
        acknowledge(board)
    assert len(restarts) == 1
    setup(board, [0, 5, 1, 0, 0, 0, 0, 0])
    board.reset()
    assert len(restarts) == 2 and board.address == 0 and not board.replies
    setup(board, [0, 5, 16, 0, 0, 0, 0, 0], error=1)
    assert board.new_address is None and not board.replies
    for request in ([0, 5, 128, 0, 0, 0, 0, 0], [0, 5, 1, 0, 1, 0, 0, 0]):
        setup(board, request)
        assert board.new_address is None and not board.replies


def test_certificate_space():
    size = 513 - len(usb_live.firmware.CERTIFICATE)
    try:
        usb_live.start(None, [], [0] * size)
    except ValueError as ex:
        assert "513 words" in str(ex)
    else:
        raise AssertionError("both certificates must fit before loading either")


def test_usb_fs_verdicts():
    # registers 74 and 75: finished, half, words; CRC-16 good, aligned
    half, finished, aligned = 1 << 12, 1 << 10, 8
    assert usb_fs_chip.verdict(1 << 11 | finished | 6, 2) == ("data 12 bytes", False)
    assert usb_fs_chip.verdict(half | finished | 2, 2 | aligned) == ("data 3 bytes", True)
    assert usb_fs_chip.verdict(half | finished | 2, 1 | aligned) == ("token", True)
    assert usb_fs_chip.verdict(half | finished | 2, aligned) == ("token", False)
    empty = bytes([usb_board.DATA1, 0, 0])
    assert usb_fs_check.check(0, empty) == (True, "DATA1")
    assert usb_fs_check.chip_good(2 | aligned, empty)
    assert not usb_fs_check.chip_good(2, empty)
    # a token is three bytes, however good the CRC-16 of a longer one
    long = bytes([0x2D, 1, 2, 0, 0])
    long = long[:3] + usb_fs_check.crc16(long[1:3]).to_bytes(2, "little")
    assert not usb_fs_check.check(0, long)[0]


test_set_configuration_resets_the_report_toggle()
test_usb_fs_verdicts()
test_a_lost_ack()
test_a_lost_ack_and_a_late_status_packet()
test_address_on_status_ack()
test_certificate_space()
