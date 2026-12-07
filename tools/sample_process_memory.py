"""Mide el proceso propio del ensayo con contadores de Windows, sin paquetes."""
import ctypes
from ctypes import wintypes
import json
import sys
import time
from pathlib import Path

running_file, result_file, expected_exe = map(Path, sys.argv[1:4])
deadline = time.monotonic() + 150
while not running_file.is_file():
    if time.monotonic() > deadline: raise SystemExit('El ensayo no publicó su PID.')
    time.sleep(.1)
state = json.loads(running_file.read_text(encoding='utf-8-sig'))
pid = int(state['pid'])
kernel = ctypes.WinDLL('kernel32', use_last_error=True)
psapi = ctypes.WinDLL('psapi', use_last_error=True)
kernel.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
kernel.OpenProcess.restype = wintypes.HANDLE
handle = kernel.OpenProcess(0x1000 | 0x10, False, pid)
if not handle: raise ctypes.WinError(ctypes.get_last_error())

class Counters(ctypes.Structure):
    _fields_ = [('cb', wintypes.DWORD), ('faults', wintypes.DWORD)] + [(name, ctypes.c_size_t) for name in ['peak_ws', 'working_set', 'peak_paged', 'paged', 'peak_nonpaged', 'nonpaged', 'pagefile', 'peak_pagefile', 'private']]

kernel.QueryFullProcessImageNameW.argtypes = [wintypes.HANDLE, wintypes.DWORD, wintypes.LPWSTR, ctypes.POINTER(wintypes.DWORD)]
kernel.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
kernel.CloseHandle.argtypes = [wintypes.HANDLE]
psapi.GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(Counters), wintypes.DWORD]
try:
    path = ctypes.create_unicode_buffer(32768)
    size = wintypes.DWORD(len(path))
    if not kernel.QueryFullProcessImageNameW(handle, 0, path, ctypes.byref(size)): raise ctypes.WinError(ctypes.get_last_error())
    if Path(path.value).resolve() != expected_exe.resolve(): raise SystemExit('El PID no corresponde al ejecutable candidato.')
    samples = []
    start = time.monotonic()
    while time.monotonic() < deadline:
        counters = Counters()
        counters.cb = ctypes.sizeof(counters)
        if not psapi.GetProcessMemoryInfo(handle, ctypes.byref(counters), counters.cb): break
        samples.append({'seconds': round(time.monotonic()-start, 3), 'working_set_bytes': counters.working_set, 'private_bytes': counters.private, 'lifetime_peak_working_set_bytes': counters.peak_ws})
        if result_file.is_file(): break
        code = wintypes.DWORD()
        if not kernel.GetExitCodeProcess(handle, ctypes.byref(code)) or code.value != 259: break
        time.sleep(.1)
    complete = result_file.is_file() and bool(samples)
    output = {'complete': complete, 'interval_seconds': .1, 'source': 'Windows GetProcessMemoryInfo on verified candidate PID', 'samples': samples, 'peak_working_set_bytes': max((s['lifetime_peak_working_set_bytes'] for s in samples), default=0), 'peak_private_observed_bytes': max((s['private_bytes'] for s in samples), default=0)}
    target = result_file.with_name(result_file.stem+'_memory.json')
    target.write_text(json.dumps(output, indent=2)+'\n', encoding='utf-8', newline='\n')
    print(json.dumps({'complete': complete, 'samples': len(samples), 'peak_working_set_mib': round(output['peak_working_set_bytes']/1048576, 2), 'peak_private_observed_mib': round(output['peak_private_observed_bytes']/1048576, 2)}), flush=True)
    if not complete: raise SystemExit(1)
finally:
    kernel.CloseHandle(handle)
