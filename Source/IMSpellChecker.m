/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#import "Common.h"
#import "IMSpellChecker.h"
#import "NSString+Extensions.h"

NS_ASSUME_NONNULL_BEGIN

@interface IMSpellChecker() // private interfce

@end

NS_ASSUME_NONNULL_END

#pragma mark -

@implementation IMSpellChecker

- (instancetype)init {
    self = [super init];
    if (self) {
    }
    return self;
}

#pragma mark - Spellchecking

#pragma mark - NSSpellServerDelegate

/*
    Search for a misspelled word in a given string, using the specified language, and
    mark the first misspelled word found by returning its range within the string.
 */
- (NSRange)spellServer:(NSSpellServer *)sender
findMisspelledWordInString:(NSString *)stringToCheck
              language:(NSString *)language
              ordCount:(NSInteger *)wordCount
             countOnly:(BOOL)countOnly {
    DLog(@"%@ checking misspelled words in '%@'", SW_NAME, stringToCheck);
    return NSMakeRange(0, stringToCheck.length);
}

/*
    Suggest guesses for the correct spelling of the given
    misspelled word in the specified language.
    
    // TODO: Create a map of corrections from last API results?
 */
//- (NSArray<NSString *> *)spellServer:(NSSpellServer *)sender
//               suggestGuessesForWord:(NSString *)word
//                          inLanguage:(NSString *)language {
//    DLog(@"%@ suggesting guesses for word '%@'", SW_NAME, word);
//    return @[];
//}

@end
