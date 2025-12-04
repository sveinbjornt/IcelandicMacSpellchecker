/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PythonBridge : NSObject

+ (instancetype)sharedInstance;

- (BOOL)initialize;
- (void)cleanup;

- (BOOL)isWordCorrect:(NSString *)word;
- (NSArray<NSString *> *)suggestionsForWord:(NSString *)word maxSuggestions:(NSInteger)maxSuggestions;

@end

NS_ASSUME_NONNULL_END
