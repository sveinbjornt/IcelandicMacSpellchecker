#!/bin/sh

clang -o test_spellchecker test_spellchecker.m Source/PythonBridge.m Source/Util/NSString+Extensions.m -framework Foundation -I Python/python/include/python3.10 -I Source -L Python/python/lib -lpython3.10 -Wno-deprecated-declarations -DDEBUG=1 && DYLD_LIBRARY_PATH=Python/python/lib ./test_spellchecker
