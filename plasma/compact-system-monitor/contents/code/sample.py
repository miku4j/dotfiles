"""Read local GPU sensors and physical network counters; no persistent state."""
import glob
import json
import pathlib
import subprocess
import time


def read(path):
    try:
        return pathlib.Path(path).read_text().strip()
    except OSError:
        return ""


def number(path, scale=1):
    try:
        return float(read(path)) / scale
    except ValueError:
        return None


def gpu():
    for card in sorted(glob.glob('/sys/class/drm/card[0-9]*/device')):
        if read(card + '/vendor') not in ('0x1002', '0x8086'):
            continue
        usage = number(card + '/gpu_busy_percent')
        temperature = None
        for hwmon in sorted(glob.glob(card + '/hwmon/hwmon*')):
            candidates = sorted(glob.glob(hwmon + '/temp*_input'))
            candidates.sort(key=lambda p: read(p.replace('_input', '_label')).lower() != 'edge')
            for sensor in candidates:
                temperature = number(sensor, 1000)
                if temperature is not None:
                    break
            if temperature is not None:
                break
        if usage is not None or temperature is not None:
            return usage, temperature
    try:
        result = subprocess.run(
            ['nvidia-smi', '--query-gpu=utilization.gpu,temperature.gpu',
             '--format=csv,noheader,nounits'], capture_output=True, text=True,
            timeout=0.7, check=True)
        values = result.stdout.splitlines()[0].split(',')
        return float(values[0]), float(values[1])
    except (OSError, subprocess.SubprocessError, ValueError, IndexError):
        return None, None


def snapshot():
    usage, temperature = gpu()
    interfaces = {}
    # Physical interfaces avoid loopback, Docker, bridge and VPN double counting.
    for interface in pathlib.Path('/sys/class/net').iterdir():
        if not (interface / 'device').exists() or read(interface / 'operstate') != 'up':
            continue
        rx = number(interface / 'statistics/rx_bytes')
        tx = number(interface / 'statistics/tx_bytes')
        if rx is not None and tx is not None:
            interfaces[interface.name] = [rx, tx]
    return dict(gpu=usage, temperature=temperature,
                interfaces=interfaces, time=time.monotonic())


if __name__ == '__main__':
    print(json.dumps(snapshot()))
