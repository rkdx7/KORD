#!/usr/bin/env python3
"""Run Lua tests using a Lua executable or the system LuaJIT library (Linux)."""
import ctypes
import ctypes.util
from pathlib import Path
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
runner = shutil.which('lua5.1') or shutil.which('luajit') or shutil.which('lua')
if runner:
    sys.exit(subprocess.call([runner, 'tests/model_test.lua'], cwd=root))
libname = ctypes.util.find_library('luajit-5.1')
if not libname and Path('/usr/lib64/libluajit-5.1.so.2').exists():
    libname = '/usr/lib64/libluajit-5.1.so.2'
if not libname:
    sys.exit('Install Lua 5.1 or LuaJIT, then run lua tests/model_test.lua.')
lib = ctypes.CDLL(libname)
lib.luaL_newstate.restype = ctypes.c_void_p
lib.luaL_openlibs.argtypes = [ctypes.c_void_p]
lib.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
lib.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
lib.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
lib.lua_tolstring.restype = ctypes.c_char_p
lib.lua_close.argtypes = [ctypes.c_void_p]
state = lib.luaL_newstate()
lib.luaL_openlibs(state)
# Run from the repository root, even when called from another directory.
import os
os.chdir(root)
code = b'dofile("tests/model_test.lua")'
status = lib.luaL_loadstring(state, code) or lib.lua_pcall(state, 0, -1, 0)
if status:
    print(lib.lua_tolstring(state, -1, None).decode(), file=sys.stderr)
lib.lua_close(state)
sys.exit(1 if status else 0)
