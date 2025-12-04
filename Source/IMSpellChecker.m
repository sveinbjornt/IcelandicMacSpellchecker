/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#import "Common.h"
#import "IMSpellChecker.h"
#import "PythonBridge.h"
#import "NSString+Extensions.h"

NS_ASSUME_NONNULL_BEGIN

@interface IMSpellChecker() // private interfce
@property (nonatomic, strong) PythonBridge *pythonBridge;
@end

NS_ASSUME_NONNULL_END

#pragma mark -

@implementation IMSpellChecker

- (instancetype)init {
    self = [super init];
    if (self) {
        _pythonBridge = [PythonBridge sharedInstance];
        BOOL success = [_pythonBridge initialize];
        if (!success) {
            DLog(@"Failed to initialize Python bridge");
            return nil;
        }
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
    DLog(@"%@ checking: '%@'", SW_NAME, stringToCheck);

    // Extract words using NSLinguisticTagger
    NSLinguisticTagger *tagger = [[NSLinguisticTagger alloc] initWithTagSchemes:@[NSLinguisticTagSchemeTokenType]
                                                                         options:0];
    tagger.string = stringToCheck;

    __block NSRange misspelledRange = NSMakeRange(NSNotFound, 0);

    [tagger enumerateTagsInRange:NSMakeRange(0, stringToCheck.length)
                          scheme:NSLinguisticTagSchemeTokenType
                         options:NSLinguisticTaggerOmitWhitespace | NSLinguisticTaggerOmitPunctuation
                      usingBlock:^(NSLinguisticTag tag, NSRange tokenRange, NSRange sentenceRange, BOOL *stop) {
        if ([tag isEqualToString:NSLinguisticTagWord]) {
            NSString *word = [stringToCheck substringWithRange:tokenRange];

            // Check word with Python/BÍN
            BOOL isCorrect = [self.pythonBridge isWordCorrect:word];

            if (!isCorrect) {
                DLog(@"Misspelled word found: '%@' at range %@", word, NSStringFromRange(tokenRange));
                misspelledRange = tokenRange;
                *stop = YES;
            }
        }
    }];

    return misspelledRange;
}

/*
    Suggest guesses for the correct spelling of the given
    misspelled word in the specified language.
 */
- (NSArray<NSString *> *)spellServer:(NSSpellServer *)sender
               suggestGuessesForWord:(NSString *)word
                          inLanguage:(NSString *)language {
    DLog(@"%@ suggesting guesses for word '%@'", SW_NAME, word);

    // Get suggestions from reynir-correct (max 10 suggestions)
    NSArray<NSString *> *suggestions = [self.pythonBridge suggestionsForWord:word maxSuggestions:10];

    DLog(@"Returning %ld suggestions for '%@'", (long)suggestions.count, word);
    return suggestions;
}

@end
