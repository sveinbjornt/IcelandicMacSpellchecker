/*
 * This file is part of the Málfríður macOS Service
 * Copyright (c) 2025 Miðeind ehf.
 * Author: Sveinbjorn Thordarson
 */

#import <Cocoa/Cocoa.h>

#import "Common.h"
#import "IMSpellChecker.h"

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        // Create spell server and our delegate
        NSSpellServer *spellServer = [NSSpellServer new];
        IMSpellChecker *spellChecker = [IMSpellChecker new];
        
        // Register language
        BOOL success = [spellServer registerLanguage:LANGUAGE byVendor:SW_NAME];
        if (success) {
            // Start spell server
            DLog(@"Registered NSSpellServer with vendor '%@' and language '%@'", SW_NAME, LANGUAGE);
            [spellServer setDelegate:spellChecker];
            [spellServer run];
            DLog(@"%@ spellchecker died", SW_NAME);
        } else {
            DLog(@"Unable to register '%@' spellchecker", SW_NAME);
        }
        
        return 0;
    }
}
