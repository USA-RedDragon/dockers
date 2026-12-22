import os
import pathlib
import subprocess
import sys
import tempfile
import time
import urllib.request


def pre_fork(server, worker):
    assert server._control_server is None, 'control socket initialized before first worker fork'


def app(environ, start_response):
    start_response('200 OK', [('Content-Type', 'text/plain')])
    return [b'fork-probe-ok']


if __name__ == '__main__':
    root = str(pathlib.Path(__file__).resolve().parent)
    with tempfile.TemporaryDirectory() as tmp:
        cmd = [sys.executable, '-m', 'gunicorn', '--chdir', root, '-c', f'{root}/probe.py', '-b', '127.0.0.1:18903', '-w', '1', 'probe:app']
        with subprocess.Popen(cmd, cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**os.environ, 'PYTHONPATH':root}) as proc:
            success = False
            try:
                end = time.monotonic()+15
                while time.monotonic()<end and proc.poll() is None:
                    try:
                        with urllib.request.urlopen('http://127.0.0.1:18903/', timeout=1) as resp:
                            success = resp.status == 200 and resp.read() == b'fork-probe-ok'
                        if success: break
                    except OSError:
                        time.sleep(0.1)
            finally:
                if proc.poll() is None:
                    proc.terminate()
                logs = proc.communicate(timeout=10)[0]
            print(logs, end='')
            assert success, 'Gunicorn fork regression probe failed'
