/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#define SW_NAME         @"IcelandicMacSpellcheck"
#define SW_AUTHOR       @"Sveinbjörn Þórðarson"
#define LANGUAGE        @"is"

// Logging
#ifdef DEBUG
    #define DLog(...) NSLog(__VA_ARGS__)
#else
    #define DLog(...)
#endif
