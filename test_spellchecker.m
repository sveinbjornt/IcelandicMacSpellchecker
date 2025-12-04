/*
 * Simple test program for the Icelandic spell checker
 */

#import <Foundation/Foundation.h>
#import "Source/PythonBridge.h"

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSLog(@"Testing Icelandic Spell Checker...\n");

        PythonBridge *bridge = [PythonBridge sharedInstance];

        if (![bridge initialize]) {
            NSLog(@"❌ Failed to initialize Python bridge");
            return 1;
        }

        NSLog(@"✅ Python bridge initialized successfully\n");

        // Test some Icelandic words
        NSArray *testWords = @[
            @"hestur",      // horse - correct
            @"íslenska",    // Icelandic - correct
            @"bjór",        // beer - correct
            @"xxxzzz",      // nonsense - incorrect
            @"hallo",       // hello (incorrect in Icelandic)
            @"bíll",        // car - correct
            @"vetvangur",
        ];

        for (NSString *word in testWords) {
            BOOL isCorrect = [bridge isWordCorrect:word];
            NSLog(@"  %@ '%@': %@", isCorrect ? @"✅" : @"❌", word, isCorrect ? @"correct" : @"incorrect");

            // If incorrect, get suggestions
            if (!isCorrect) {
                NSArray<NSString *> *suggestions = [bridge suggestionsForWord:word maxSuggestions:5];
                if (suggestions.count > 0) {
                    NSLog(@"     Suggestions: %@", [suggestions componentsJoinedByString:@", "]);
                }
            }
        }

        NSLog(@"\n✅ Test complete!");

        [bridge cleanup];
    }
    return 0;
}
