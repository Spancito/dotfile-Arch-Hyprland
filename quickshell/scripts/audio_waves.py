import math
import os
import select
import signal
import struct
import subprocess
import sys
import time

running = True

def stop_handler(signum, frame):
    global running
    running = False

signal.signal(signal.SIGTERM, stop_handler)
signal.signal(signal.SIGINT, stop_handler)

proc = subprocess.Popen(
    [
        "pw-record",
        "--raw",
        "--format=s16",
        "--rate=16000",
        "--channels=1",
        "-P",
        "{ stream.capture.sink = true node.latency = 256/16000 }",
        "-"
    ],
    stdout=subprocess.PIPE,
    stderr=subprocess.DEVNULL,
    env={**os.environ, "PIPEWIRE_LATENCY": "256/16000"}
)

fd = proc.stdout.fileno()
os.set_blocking(fd, False)

sample_rate = 16000
window_samples = 512
window_bytes = window_samples * 2
hop_samples = 256
hop_bytes = hop_samples * 2
num_bars = 48
freqs = [60.0 * ((4200.0 / 60.0) ** (i / (num_bars - 1))) for i in range(num_bars)]
coeffs = [2.0 * math.cos(2.0 * math.pi * f / sample_rate) for f in freqs]
smooth = [0.0] * num_bars
buf = bytearray()
last_data_time = time.monotonic()

def decay_bars():
    changed = False
    vals = []
    for b in range(num_bars):
        if smooth[b] > 0.5:
            smooth[b] *= 0.68
            if smooth[b] <= 0.5:
                smooth[b] = 0.0
            changed = True
        else:
            smooth[b] = 0.0
        vals.append(str(int(smooth[b])))
    if changed:
        sys.stdout.write(";".join(vals) + "\n")
        sys.stdout.flush()

try:
    while running:
        if proc.poll() is not None:
            break
        r, _, _ = select.select([fd], [], [], 0.015)
        if r:
            try:
                data = os.read(fd, 8192)
                if data:
                    buf.extend(data)
                    last_data_time = time.monotonic()
            except BlockingIOError:
                pass

        if len(buf) > window_bytes * 3:
            del buf[:-window_bytes * 2]

        if len(buf) >= window_bytes:
            while len(buf) >= window_bytes:
                chunk = bytes(buf[:window_bytes])
                del buf[:hop_bytes]
                samples = [s / 32768.0 for s in struct.unpack("<" + str(window_samples) + "h", chunk)]
                rms = math.sqrt(sum(s * s for s in samples) / window_samples)
                if rms < 0.002:
                    decay_bars()
                    continue
                vals = []
                for b in range(num_bars):
                    coeff = coeffs[b]
                    q1 = 0.0
                    q2 = 0.0
                    for s in samples:
                        q0 = coeff * q1 - q2 + s
                        q2 = q1
                        q1 = q0
                    mag = math.sqrt(max(0.0, q1 * q1 + q2 * q2 - q1 * q2 * coeff))
                    gain = 1.0 + 0.9 * (b / num_bars)
                    level = min(100.0, math.sqrt(mag) * 45.0 * gain)
                    if level > smooth[b]:
                        smooth[b] = smooth[b] + (level - smooth[b]) * 0.65
                    else:
                        smooth[b] = smooth[b] * 0.82
                    vals.append(str(int(smooth[b])))
                sys.stdout.write(";".join(vals) + "\n")
                sys.stdout.flush()
        else:
            if time.monotonic() - last_data_time > 0.08:
                decay_bars()
            time.sleep(0.008)
except (BrokenPipeError, KeyboardInterrupt):
    pass
finally:
    proc.terminate()
    try:
        proc.wait(timeout=1)
    except Exception:
        proc.kill()
