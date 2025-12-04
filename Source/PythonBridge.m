/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#import "PythonBridge.h"
#import "Common.h"
#import <Python.h>

@interface PythonBridge()
@property (nonatomic, assign) PyObject *binModule;
@property (nonatomic, assign) PyObject *binInstance;
@end

@implementation PythonBridge

+ (instancetype)sharedInstance {
    static PythonBridge *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _binModule = NULL;
        _binInstance = NULL;
    }
    return self;
}

- (BOOL)initialize {
    @synchronized(self) {
        if (Py_IsInitialized()) {
            DLog(@"Python already initialized");
            return YES;
        }

        // Set Python home to our embedded Python
        NSString *bundlePath = [[NSBundle mainBundle] bundlePath];
        NSString *pythonHome = [bundlePath stringByAppendingPathComponent:@"Contents/Frameworks"];

        // Check if we're running from bundle or from development/test
        NSFileManager *fm = [NSFileManager defaultManager];
        if (![fm fileExistsAtPath:[pythonHome stringByAppendingPathComponent:@"python3.10"]]) {
            // Not in bundle, try development path
            NSString *devPath = [bundlePath stringByAppendingPathComponent:@"Python/python"];
            if ([fm fileExistsAtPath:[devPath stringByAppendingPathComponent:@"lib/python3.10"]]) {
                pythonHome = devPath;
            }
        }

        DLog(@"Setting Python home to: %@", pythonHome);

        // Convert to wide string for Python 3
        const char *pythonHomeUTF8 = [pythonHome UTF8String];
        wchar_t *pythonHomeWide = Py_DecodeLocale(pythonHomeUTF8, NULL);

        if (pythonHomeWide == NULL) {
            DLog(@"Failed to decode Python home path");
            return NO;
        }

        Py_SetPythonHome(pythonHomeWide);

        // Initialize Python
        Py_Initialize();

        if (!Py_IsInitialized()) {
            DLog(@"Failed to initialize Python");
            PyMem_RawFree(pythonHomeWide);
            return NO;
        }

        DLog(@"Python initialized successfully");
        PyMem_RawFree(pythonHomeWide);

        // Import islenska module
        PyObject *islenkaModule = PyImport_ImportModule("islenska");
        if (islenkaModule == NULL) {
            DLog(@"Failed to import islenska module");
            PyErr_Print();
            return NO;
        }

        // Get Bin class
        PyObject *binClass = PyObject_GetAttrString(islenkaModule, "Bin");
        Py_DECREF(islenkaModule);

        if (binClass == NULL) {
            DLog(@"Failed to get Bin class");
            PyErr_Print();
            return NO;
        }

        // Create Bin instance
        self.binInstance = PyObject_CallObject(binClass, NULL);
        Py_DECREF(binClass);

        if (self.binInstance == NULL) {
            DLog(@"Failed to create Bin instance");
            PyErr_Print();
            return NO;
        }

        DLog(@"BÍN instance created successfully");
        return YES;
    }
}

- (void)cleanup {
    @synchronized(self) {
        if (self.binInstance) {
            Py_DECREF(self.binInstance);
            self.binInstance = NULL;
        }

        if (Py_IsInitialized()) {
            Py_Finalize();
            DLog(@"Python finalized");
        }
    }
}

- (BOOL)isWordCorrect:(NSString *)word {
    @synchronized(self) {
        if (!self.binInstance) {
            DLog(@"Bin instance not initialized");
            return NO;
        }

        // Call bin.lookup(word)
        PyObject *lookupMethod = PyObject_GetAttrString(self.binInstance, "lookup");
        if (lookupMethod == NULL) {
            DLog(@"Failed to get lookup method");
            PyErr_Print();
            return NO;
        }

        PyObject *wordObj = PyUnicode_FromString([word UTF8String]);
        PyObject *args = PyTuple_Pack(1, wordObj);
        PyObject *result = PyObject_CallObject(lookupMethod, args);
        Py_DECREF(args);
        Py_DECREF(lookupMethod);

        if (result == NULL) {
            DLog(@"Failed to call lookup method for word '%@'", word);
            PyErr_Print();
            return NO;
        }

        // islenska.Bin.lookup() returns (word, results_iterator)
        // We need to check if the iterator has any items
        BOOL isCorrect = NO;

        if (PyTuple_Check(result) && PyTuple_Size(result) == 2) {
            // Get the second element (the results iterator)
            PyObject *resultsIter = PyTuple_GetItem(result, 1);  // Borrowed reference

            if (resultsIter) {
                // Try to get the first item from the iterator
                PyObject *iter = PyObject_GetIter(resultsIter);
                if (iter) {
                    PyObject *first = PyIter_Next(iter);
                    if (first) {
                        DLog(@"lookup('%@') found matches in BÍN", word);
                        isCorrect = YES;
                        Py_DECREF(first);
                    } else {
                        DLog(@"lookup('%@') found no matches in BÍN", word);
                        if (PyErr_Occurred()) {
                            PyErr_Clear();
                        }
                        isCorrect = NO;
                    }
                    Py_DECREF(iter);
                }
            }
        } else {
            DLog(@"lookup('%@') returned unexpected format", word);
        }

        Py_DECREF(result);

        DLog(@"Word '%@' is %@", word, isCorrect ? @"correct" : @"incorrect");
        return isCorrect;
    }
}

- (NSArray<NSString *> *)suggestionsForWord:(NSString *)word {
    // TODO: Implement suggestions using GreynirCorrect or similar
    // For now, return empty array
    return @[];
}

- (void)dealloc {
    [self cleanup];
}

@end
