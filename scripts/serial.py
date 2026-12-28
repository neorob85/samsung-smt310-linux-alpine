#!/usr/bin/env python3
"""Run a command in the tablet's root shell over USB serial. Usage: serial.py 'command' [seconds]"""
import glob
import os
import select
import sys
import termios
import time
import tty

if len(sys.argv) < 2:
    sys.exit(__doc__)
port = os.environ.get('TTY') or next(iter(sorted(glob.glob('/dev/ttyACM*'))), None)
if not port:
    sys.exit('no /dev/ttyACM*: is the tablet connected and running Linux?')
for _ in range(40):  # ModemManager can keep the port busy for the first seconds
    try:
        fd = os.open(port, os.O_RDWR | os.O_NOCTTY | os.O_NONBLOCK)
        break
    except PermissionError:
        sys.exit(f'no permission on {port}: add your user to the "dialout" group')
    except OSError:
        time.sleep(1)
else:
    sys.exit(f'{port} is busy')
tty.setraw(fd)
attr = termios.tcgetattr(fd)
attr[2] |= termios.CLOCAL
termios.tcsetattr(fd, termios.TCSANOW, attr)
end = 'DONE%d' % os.getpid()
os.write(fd, ('\n' + sys.argv[1] + '\necho ' + end[:4] + '""' + end[4:] + '\n').encode())
data, limit = b'', time.time() + (float(sys.argv[2]) if len(sys.argv) > 2 else 20)
while time.time() < limit and end.encode() not in data:
    if select.select([fd], [], [], 0.5)[0]:
        try:
            data += os.read(fd, 65536)
        except BlockingIOError:
            pass
sys.stdout.write(data.decode(errors='replace').replace('\r', ''))
