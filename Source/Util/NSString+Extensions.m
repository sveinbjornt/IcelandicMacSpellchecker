/*
 * This file is part of the IcelandicMacSpellchecker macOS Service
 * Copyright (c) 2025 Sveinbjörn Þórðarson
 */

#import "NSString+Extensions.h"

@implementation NSString (Extensions)

- (NSString *)stringByStrippingTrailingWhitespaceAndNewlines {
    if (self.length == 0) {
        return @"";
    }
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"\\s+$"
                                                                           options:NSRegularExpressionCaseInsensitive
                                                                             error:nil];
    return [regex stringByReplacingMatchesInString:self
                                           options:0
                                             range:NSMakeRange(0, [self length])
                                      withTemplate:@""];
}

@end
