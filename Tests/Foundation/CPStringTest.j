@import <Foundation/CPString.j>
@import <Foundation/CPCharacterSet.j>

@implementation CPStringTest : OJTestCase


- (void)testStringByReplacingOccurrencesOfStringWithString
{
    var expectedString = @"hello world. A new world!",
        dummyString = @"hello woold. A new woold!",
        actualString = [dummyString stringByReplacingOccurrencesOfString:@"woold" withString:@"world"];

    [self assertTrue:(expectedString === actualString)
             message:"stringByAppendingFormat: expected:" + expectedString + " actual:" + actualString];
}

- (void)testStringByReplacingWithRegexCharacters
{
    var stringToTest = "${foo} {foo}",
        result = [stringToTest stringByReplacingOccurrencesOfString:"${foo}" withString:"BAR"];

    [self assert:result equals:"BAR {foo}"];
}

- (void)testStringByReplacingWithReplacementPatterns
{
    // What String.prototype.replace reads in a replacement ($&, $1, $$, $`, $') is text here.
    [self assert:@"[$&] b [$&]" equals:[@"a b a" stringByReplacingOccurrencesOfString:@"a" withString:@"[$&]"]];
    [self assert:@"$1$$ b $1$$" equals:[@"a b a" stringByReplacingOccurrencesOfString:@"a" withString:@"$1$$"]];
    [self assert:@"a$`b" equals:[@"a.b" stringByReplacingOccurrencesOfString:@"." withString:@"$`"]];
    [self assert:@"a $' d" equals:[@"a (c) d" stringByReplacingOccurrencesOfString:@"(c)" withString:@"$'"]];

    [self assert:@"A $& $& $&" equals:[@"A a A a" stringByReplacingOccurrencesOfString:@"a" withString:@"$&" options:CPCaseInsensitiveSearch range:CPMakeRange(2, 5)]];
}

- (void)testStringByReplacingTargetIsNotAPattern
{
    [self assert:@"aXb axb" equals:[@"a.b axb" stringByReplacingOccurrencesOfString:@"." withString:@"X"]];
    [self assert:@"a+b X [d] ^$ \\ | ? * {1}" equals:[@"a+b (c) [d] ^$ \\ | ? * {1}" stringByReplacingOccurrencesOfString:@"(c)" withString:@"X"]];
    [self assert:@"X (c) [d]" equals:[@"a+b (c) [d]" stringByReplacingOccurrencesOfString:@"a+b" withString:@"X"]];
    [self assert:@"a+b (c) X" equals:[@"a+b (c) [d]" stringByReplacingOccurrencesOfString:@"[d]" withString:@"X"]];
    [self assert:@"aXb" equals:[@"a\\b" stringByReplacingOccurrencesOfString:@"\\" withString:@"X"]];
    [self assert:@"X X" equals:[@"^$ ^$" stringByReplacingOccurrencesOfString:@"^$" withString:@"X"]];
    [self assert:@"aXb" equals:[@"a-/b" stringByReplacingOccurrencesOfString:@"-/" withString:@"X"]];
}

- (void)testStringByReplacingEmptyTarget
{
    [self assert:@"abc" equals:[@"abc" stringByReplacingOccurrencesOfString:@"" withString:@"X"]];
    [self assert:@"abc" equals:[@"abc" stringByReplacingOccurrencesOfString:@"" withString:@"X" options:0 range:CPMakeRange(0, 3)]];
}

- (void)testStringByAppendingFormat
{
    var format = @"%d X %d = %d",
        expectedString = "2 X 3 = 6",
        dummyString = @"",
        actualString = [dummyString stringByAppendingFormat:format, 2, 3, 6];

    [self assertTrue:(expectedString === actualString)
             message:"stringByAppendingFormat: expected:" + expectedString + " actual:" + actualString];
}

- (void)testStringWithString
{
    var original = [[CPString alloc] initWithString:"str"],
        copy = [CPString stringWithString:original];

    [self assertTrue:(original == copy) message:"Contents should be equal"];
}

- (void)testInitWithString
{
    var str = [[CPString alloc] initWithString:"str"];
    [self assert:"str" equals:str];
}

- (void)testInitWithFormat
{
    // this could be really big
    var str = [[CPString alloc] initWithFormat:"%s", "str"];
    [self assert:"str" equals:str];

    str = [[CPString alloc] initWithFormat:"%d", 42];
    [self assert:"42" equals:str];

    str = [[CPString alloc] initWithFormat:"%f", 42.2];
    [self assert:"42.2" equals:str];
}

- (void)testStringWithFormat
{
    // this could be equally big
    var str = [CPString stringWithFormat:"%s", "str"];
    [self assert:"str" equals:str];

    str = [CPString stringWithFormat:"%d", 42];
    [self assert:"42" equals:str];

    str = [CPString stringWithFormat:"%f", 42.2];
    [self assert:"42.2" equals:str];
}

- (void)testLength
{
    [self assert:0 equals:["" length]];
    [self assert:1 equals:["a" length]];
    [self assert:5 equals:["abcde" length]];
    [self assert:3 equals:["日本語" length]];
}

- (void)testCharacterAtIndex
{
    [self assert:"a" equals:["abcd" characterAtIndex:0]];
    [self assert:"b" equals:["abcd" characterAtIndex:1]];
    [self assert:"d" equals:["abcd" characterAtIndex:3]];
    [self assert:"語" equals:["日本語" characterAtIndex:2]];
}

- (void)testStringByAppendingSting
{
    [self assert:"onetwo" equals:["one" stringByAppendingString:"two"]];
}


- (void)testStringByPaddingToLength
{
    [self assert:"onebcd"
          equals:["one" stringByPaddingToLength:6
                                     withString:"abcdefg"
                                startingAtIndex:1]];
}

- (void)testComponentsSeparatedByString
{
    [self assert:["arash", "francisco", "ross", "tom"]
          equals:["arash.francisco.ross.tom" componentsSeparatedByString:"."]];
}

- (void)testSubstringFromIndex
{
    [self assert:"abcd" equals:["abcd" substringFromIndex:0]];
    [self assert:"bcd"  equals:["abcd" substringFromIndex:1]];
    [self assert:""     equals:["abcd" substringFromIndex:4]];
}

- (void)testSubstringWithRange
{
    [self assert:"bcd"   equals:["abcde" substringWithRange:CPMakeRange(1,3)]];
    [self assert:"abcde" equals:["abcde" substringWithRange:CPMakeRange(0,5)]];
    [self assert:""      equals:["abcde" substringWithRange:CPMakeRange(1,0)]];
}

- (void)testSubstringToIndex
{
    [self assert:"abcd" equals:["abcd" substringToIndex:4]];
    [self assert:"abc"  equals:["abcd" substringToIndex:3]];
    [self assert:""     equals:["abcd" substringToIndex:0]];

    var sawException = false;
    try
    {
        [@"abcd" substringToIndex:5];
    }
    catch (anException)
    {
        sawException = true;
        [self assert:CPRangeException equals:[anException name]];
    }
    [self assertTrue:sawException message:"expected CPRangeException"];
}

- (void)testBoolValue
{
    var testStrings = [
            ["  090",  YES],
            ["  YES",  YES],
            ["  true", YES],
            ["  True", YES],
            ["  tTR",  YES],
            ["  +98",  YES],
            ["  -98",  YES],
            ["  +08",  YES],
            ["  -98",  YES],
            ["  NO",    NO],
            ["  -N00",  NO],
            ["  00",    NO],
            ["  -00",   NO],
            ["  -+001", NO],
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] boolValue] equals:testStrings[i][1]];
}

- (void)testintValue
{
    var testStrings = [
            ["  090",   90],
            ["  -1",    -1],
            ["  3.1415", 3],
            ["  2.7183", 2],
            ["  -0",     0],
            ["  00",     0],
            ["  -00",    0],
            ["  +001",   1],
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] intValue] equals:testStrings[i][1]];
    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] integerValue] equals:testStrings[i][1]];
}

- (void)testCommonPrefixWithString
{
    var testStringsCase = [
            ["Hello", "Helicopter", "Hel"],
            ["Tester", "Taser", "T"],
            ["Abcd", "Abcd", "Abcd"],
            ["A long string", "A longer string", "A long"]
        ];

    var testStringsCaseless = [
            ["hElLo", "HeLiCoPtEr", "hEl"],
            ["tEsTeR", "TaSeR", "t"],
            ["aBcD", "AbCd", "aBcD"],
            ["a LoNg StRiNg", "A lOnGeR sTrInG", "a LoNg"]
        ];

    for (var i = 0; i < testStringsCase.length; i++)
        [self assert: [testStringsCase[i][0] commonPrefixWithString:testStringsCase[i][1]]
              equals: testStringsCase[i][2]];

    for (var i = 0; i < testStringsCaseless.length; i++)
        [self assert: [testStringsCaseless[i][0] commonPrefixWithString: testStringsCaseless[i][1]
                                                 options: CPCaseInsensitiveSearch]
              equals: testStringsCaseless[i][2]];
}

- (void)testCapitalizedString
{
    var testStrings = [
            ["", ""],
            ["hElLo wOrLd", "Hello World"],
            [" monkey-Cow", " Monkey-cow"],
            ["tHe QuicK bRowN-Fox JumPed_Over +the LaZy%dog", "The Quick Brown-fox Jumped_over +the Lazy%dog"]
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] capitalizedString] equals:testStrings[i][1]];
}

- (void)testUppercaseString
{
    var str = "This is a test";
    [self assert:[str uppercaseString] equals:"THIS IS A TEST"];
}

- (void)testLowercaseString
{
    var str = "This Is A TEST";
    [self assert:"this is a test" equals:[str lowercaseString]];
}

- (void)testStringWithHash
{
    [self assert:"000000" equals:[CPString stringWithHash:0]];
    [self assert:"000001" equals:[CPString stringWithHash:1]];
    [self assert:"00000a" equals:[CPString stringWithHash:10]];
    [self assert:"000010" equals:[CPString stringWithHash:16]];
    [self assert:"ffffff" equals:[CPString stringWithHash:16777215]];
}

- (void)testStringByAppendingPathComponent
{
    var testStrings = [
            ["/tmp/", "scratch.tiff", "/tmp/scratch.tiff"],
            ["/tmp///", "scratch.tiff", "/tmp/scratch.tiff"],
            ["/tmp///", "///scratch.tiff", "/tmp/scratch.tiff"],
            ["/tmp", "scratch.tiff", "/tmp/scratch.tiff"],
            ["/tmp///", "scratch.tiff", "/tmp/scratch.tiff"],
            ["/tmp///", "///scratch.tiff", "/tmp/scratch.tiff"],
            ["/", "scratch.tiff", "/scratch.tiff"],
            ["", "scratch.tiff", "scratch.tiff"],
            ["", "", ""],
            ["", "/", ""],
            ["/", "/", "/"],
            ["/tmp", nil, "/tmp"],
            ["/tmp", "/", "/tmp"],
            ["/tmp/", "", "/tmp"]
        ];

    for (var i = 0; i < testStrings.length; i++)
    {
        var result = [testStrings[i][0] stringByAppendingPathComponent:testStrings[i][1]];

        [self assertTrue:result === testStrings[i][2] message:"Value <" + testStrings[i][0] + "> Adding <" + testStrings[i][1] + "> Expected <" + testStrings[i][2] + "> was <" + result + ">"];
    }
}

- (void)testStringByAppendingPathExtension
{
    var testStrings = [
            ["/tmp/scratch.old", "tiff", "/tmp/scratch.old.tiff"],
            ["/tmp/scratch.", "tiff", "/tmp/scratch..tiff"],
            ["/tmp///", "tiff", "/tmp.tiff"],
            ["scratch", "tiff", "scratch.tiff"],
            ["/", "tiff", "/"],
            ["", "tiff", ""]
        ];

    for (var i = 0; i < testStrings.length; i++)
    {
        var result = [testStrings[i][0] stringByAppendingPathExtension:testStrings[i][1]];

        [self assertTrue:result === testStrings[i][2] message:"Value <" + testStrings[i][0] + "> Adding <" + testStrings[i][1] + "> Expected <" + testStrings[i][2] + "> was <" + result + ">"];
    }
}

- (void)testStringByDeletingLastPathComponent
{
    var testStrings = [
            ["/tmp/scratch.tiff", "/tmp"],
            ["/tmp/lock/", "/tmp"],
            ["/tmp/", "/"],
            ["/tmp", "/"],
            ["/", "/"],
            ["scratch.tiff", ""],
            ["a/b/c/d//////",  "a/b/c"],
            ["a/b/////////c/d//////",  "a/b/c"],
            ["a/b/././././c/d/./././", "a/b/././././c/d/./."],
            [@"a/b/././././d////", "a/b/./././."],
            [@"~/a", "~"],
            [@"~/a/", "~"],
            [@"../../", ".."],
            [@"", ""]
        ];

    for (var i = 0; i < testStrings.length; i++)
    {
        var result = [testStrings[i][0] stringByDeletingLastPathComponent];

        [self assertTrue:result === testStrings[i][1] message:"Value <" + testStrings[i][0] + "> Expected <" + testStrings[i][1] + "> was <" + result + ">"];
    }
}

- (void)testPathWithComponents
{
    var testStrings = [
            [["tmp", "scratch"], "tmp/scratch"],
            [["/", "tmp", "scratch"], "/tmp/scratch"],
            [["/", "tmp", "/", "scratch"], "/tmp/scratch"],
            [["/", "tmp", "scratch", "/"], "/tmp/scratch"],
            [["/", "tmp", "scratch", ""], "/tmp/scratch"],
            [["", "/tmp", "scratch", ""], "/tmp/scratch"],
            [["", "tmp", "scratch", ""], "tmp/scratch"],
            [["/"], "/"],
            [["/", "/", "/"], "/"],
            [["", "", ""], ""],
            [[""], ""]
        ];

    for (var i = 0; i < testStrings.length; i++)
    {
        var result = [CPString pathWithComponents:testStrings[i][0]];

        [self assertTrue:result === testStrings[i][1] message:"Value <" + testStrings[i][0] + "> Expected [" + testStrings[i][1] + "] was [" + result + "]"];
    }
}

- (void)testPathComponents
{
    var testStrings = [
            ["tmp/scratch", ["tmp", "scratch"]],
            ["/tmp/scratch", ["/", "tmp", "scratch"]],
            ["/tmp/scratch/", ["/", "tmp", "scratch", "/"]],
            ["/tmp/", ["/", "tmp", "/"]],
            ["/////tmp/////scratch///", ["/", "tmp", "scratch", "/"]],
            ["scratch.tiff", ["scratch.tiff"]],
            ["/", ["/"]],
            ["", [""]]
        ];

    for (var i = 0; i < testStrings.length; i++)
    {
        var result = [testStrings[i][0] pathComponents];

        [self assertTrue:[result isEqualToArray:testStrings[i][1]] message:"Expected [" + testStrings[i][1] + "] was [" + result + "]"];
    }
}

- (void)testLastPathComponent
{
    var testStrings = [
            ["/tmp/scratch.tiff", "scratch.tiff"],
            ["/tmp/scratch", "scratch"],
            ["/tmp/", "tmp"],
            ["scratch", "scratch"],
            ["/", "/"],
            ["", ""]
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:testStrings[i][1] equals:[testStrings[i][0] lastPathComponent]];
}

- (void)testPathExtension
{
    var testStrings = [
            ["/tmp/scratch.tiff", "tiff"],
            ["scratch.png", "png"],
            ["/tmp/scratch..tiff", "tiff"],
            ["/tmp", ""],
            ["scratch", ""],
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:testStrings[i][1] equals:[testStrings[i][0] pathExtension]];
}

- (void)testStringByDeletingPathExtension
{
    var testStrings = [
            ["/tmp/scratch.tiff", "/tmp/scratch"],
            ["scratch.png", "scratch"],
            ["/tmp/scratch..tiff", "/tmp/scratch."],
            ["/tmp", "/tmp"],
            [".tiff", ".tiff"],
            ["/", "/"],
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:testStrings[i][1] equals:[testStrings[i][0] stringByDeletingPathExtension]];
}

- (void)testHasPrefix
{
    [self assertTrue: ["abc" hasPrefix:"a"]];
    [self assertTrue: ["abc" hasPrefix:"ab"]];
    [self assertTrue: ["abc" hasPrefix:"abc"]];
    [self assertFalse:["abc" hasPrefix:"abcd"]];
    [self assertFalse:["abc" hasPrefix:"dbc"]];
    [self assertFalse:["abc" hasPrefix:"bc"]];
    [self assertFalse:["abc" hasPrefix:"c"]];
    [self assertFalse:["abc" hasPrefix:""]];
}

- (void)testHasSuffix
{
    [self assertTrue: ["abc" hasSuffix:"c"]];
    [self assertTrue: ["abc" hasSuffix:"bc"]];
    [self assertTrue: ["abc" hasSuffix:"abc"]];
    [self assertFalse:["abc" hasSuffix:"abcd"]];
    [self assertFalse:["abc" hasSuffix:"ab"]];
    [self assertFalse:["abc" hasSuffix:"b"]];
    [self assertFalse:["abc" hasSuffix:"cat"]];
    [self assertFalse:["abc" hasSuffix:""]];
}

- (void)testComponentsSeparatedByCharactersInSetEmptyString
{
    [self assert:[""]
          equals:["" componentsSeparatedByCharactersInSet:[CPCharacterSet whitespaceCharacterSet]]];
}

- (void)testComponentsSeparatedByCharactersInSetStringWithoutCharactersFromSet
{
    [self assert:["Abradab"]
          equals:["Abradab" componentsSeparatedByCharactersInSet:[CPCharacterSet whitespaceCharacterSet]]];
}

- (void)testComponentsSeparatedByCharactersInSet
{
    [self assert:["Baku", "baku", "to", "jest", "", "skład."]
          equals:["Baku baku to jest  skład." componentsSeparatedByCharactersInSet:[CPCharacterSet whitespaceCharacterSet]]];
}

- (void)testComponentsSeparatedByCharactersInSetLeadingAndTrailingCharacterFromSet
{
    [self assert:["", "Test", ""]
          equals:[" Test " componentsSeparatedByCharactersInSet:[CPCharacterSet whitespaceCharacterSet]]];
}

- (void)testComponentsSeparatedByCharactersExceptionRaiseOnNilSeparator
{
    try
    {
        [[CPString string] componentsSeparatedByCharactersInSet:nil];
        [self assert:false];
    }
    catch (anException)
    {
        [self assert:[anException name] equals:CPInvalidArgumentException];
        [self assert:[anException reason] equals:@"componentsSeparatedByCharactersInSet: the separator can't be 'nil'"];
    }
}

- (void)testIsEqual
{
    var str = "s";
    [self assert:str equals:[CPString stringWithString:str]];
    [self assert:str equals:[str copy]];
    [self assert:[str copy] equals:str];
    [self assert:[str copy] equals:[str copy]];
}

- (void)testRangeOfString
{
    // Based on the Cocoa "String Programming Guide" example.
    var searchString = @"age",
        beginsTest = @"Agencies",
        prefixRange = [beginsTest rangeOfString:searchString options:(CPCaseInsensitiveSearch)];

    [self assert:0 equals:prefixRange.location message:@"forward search for age (location)"];
    [self assert:3 equals:prefixRange.length message:@"forward search for age (length)"];

    var endsTest = @"BRICOLAGE",
        suffixRange = [endsTest rangeOfString:searchString options:(CPCaseInsensitiveSearch | CPBackwardsSearch)];

    [self assert:6 equals:suffixRange.location message:@"backwards search for age (location)"];
    [self assert:3 equals:suffixRange.length message:@"backwards search for age (length)"];
}

- (void)testRangeOfString_Anchored_Backwards
{
    var endsTest = @"AGEBRICOLAGE",
        unAnchoredSuffixRange = [endsTest rangeOfString:@"LAG" options:(CPCaseInsensitiveSearch | CPBackwardsSearch)],
        anchoredSuffixRange = [endsTest rangeOfString:@"LAG" options:(CPAnchoredSearch | CPCaseInsensitiveSearch | CPBackwardsSearch)];

    [self assert:8 equals:unAnchoredSuffixRange.location message:"backwards search for LAG"];
    [self assert:CPNotFound equals:anchoredSuffixRange.location message:"anchored backwards search for LAG"];

    anchoredSuffixRange = [endsTest rangeOfString:@"AGE" options:(CPAnchoredSearch | CPCaseInsensitiveSearch | CPBackwardsSearch)];
    [self assert:9 equals:anchoredSuffixRange.location message:"anchored backwards search for AGE"];

    anchoredSuffixRange = [endsTest rangeOfString:endsTest options:(CPAnchoredSearch | CPCaseInsensitiveSearch | CPBackwardsSearch)];
    [self assert:0 equals:anchoredSuffixRange.location message:"anchored backwards search for whole string (location)"];
    [self assert:endsTest.length equals:anchoredSuffixRange.length message:"anchored backwards search for whole string (length)"];

    anchoredSuffixRange = [endsTest rangeOfString:@"" options:(CPAnchoredSearch | CPCaseInsensitiveSearch | CPBackwardsSearch)];
    [self assert:CPNotFound equals:anchoredSuffixRange.location message:"anchored backwards search for nothing (location)"];
    [self assert:0 equals:anchoredSuffixRange.length message:"anchored backwards search for nothing (length)"];
}

- (void)testRangeOfString_options_range
{
    var testString = @"In another life you would have made a excellent criminal.",
        hitRange;

    hitRange = [testString rangeOfString:@"life" options:0 range:CPMakeRange(0, testString.length)];
    [self assert:11 equals:hitRange.location message:@"search for 'life' in full range (location)"];
    [self assert:4 equals:hitRange.length message:@"search for 'life' in full range (position)"];

    hitRange = [testString rangeOfString:@"i" options:0 range:CPMakeRange(0, testString.length)];
    [self assert:12 equals:hitRange.location message:@"search for 'i' in full range (location)"];
    [self assert:1 equals:hitRange.length message:@"search for 'i' in full range (position)"];

    hitRange = [testString rangeOfString:@"i" options:0 range:CPMakeRange(10, 20)];
    [self assert:12 equals:hitRange.location message:@"search for 'i' in partial range (location)"];
    [self assert:1 equals:hitRange.length message:@"search for 'i' in partial range (position)"];

    var sawException = false;
    try
    {
        hitRange = [testString rangeOfString:@"i" options:0 range:CPMakeRange(50, 60)];
    }
    catch (anException)
    {
        sawException = true;
        [self assert:CPRangeException equals:[anException name]];
    }
    [self assertTrue:sawException message:"expected CPRangeException"];
}

- (void)testStringByTrimmingCharactersInSet
{
    var startOneString = @".This is a test startOne",
        startManyString = @".,.This is a test startMany",
        endOneString = @"This is a test endOne.",
        endManyString = @"This is a test endMany.,.",
        bothOneString = @".This is a test bothOne,",
        bothManyString = @".,,This is a test bothMany..,",
        noneString = @"This is a test none",
        set = [CPCharacterSet characterSetWithCharactersInString:@".,"];

    [self assert:"This is a test startOne" equals:[startOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test startMany" equals:[startManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test endOne" equals:[endOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test endMany" equals:[endManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test bothOne" equals:[bothOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test bothMany" equals:[bothManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test none" equals:[noneString stringByTrimmingCharactersInSet:set]];
}

- (void)testStringByTrimmingWhitespace
{
    var startOneString = @" This is a test startOne",
        startManyString = @"   This is a test startMany",
        endOneString = @"This is a test endOne ",
        endManyString = @"This is a test endMany   ",
        bothOneString = @" This is a test bothOne ",
        bothManyString = @"   This is a test bothMany   ",
        noneString = @"This is a test none",
        set = [CPCharacterSet characterSetWithCharactersInString:@" "];

    [self assert:"This is a test startOne" equals:[startOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test startMany" equals:[startManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test endOne" equals:[endOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test endMany" equals:[endManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test bothOne" equals:[bothOneString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test bothMany" equals:[bothManyString stringByTrimmingCharactersInSet:set]];
    [self assert:"This is a test none" equals:[noneString stringByTrimmingCharactersInSet:set]];
}

- (void)testCompareOrdersByCodePoint
{
    var strings = [@"z", @"\u00E9", @"f", @"\uD83D\uDE00", @"\uFF41", @"e", @"E"],
        sorted = function(aMask)
        {
            return [strings sortedArrayUsingFunction:function(lhs, rhs)
            {
                return [lhs compare:rhs options:aMask];
            }];
        };

    // U+1F600 is the surrogates D83D DE00, and comes after U+FF41.
    [self assert:[@"E", @"e", @"f", @"z", @"\u00E9", @"\uFF41", @"\uD83D\uDE00"] equals:[strings sortedArrayUsingSelector:@selector(compare:)]];
    [self assert:[@"E", @"e", @"f", @"z", @"\u00E9", @"\uFF41", @"\uD83D\uDE00"] equals:sorted(0)];
    [self assert:[@"E", @"e", @"f", @"z", @"\u00E9", @"\uFF41", @"\uD83D\uDE00"] equals:sorted(CPNumericSearch)];
    [self assert:[@"E", @"e", @"f", @"z", @"\u00E9", @"\uD83D\uDE00", @"\uFF41"] equals:sorted(CPLiteralSearch)];
    [self assert:[@"E", @"e", @"f", @"z", @"\u00E9", @"\uD83D\uDE00", @"\uFF41"] equals:sorted(CPLiteralSearch | CPNumericSearch)];

    var pairs = [
            @"\uD83D\uDE00", @"\uFF41",
            @"a\uD83D\uDE00", @"a\uFF41",
            @"7\uD83D\uDE00", @"7\uFF41",
            @"\uD800\uDC00", @"\uFFFF",
            @"\uD83D\uDE00", @"\uE000",
            @"\uD834\uDD5E", @"\uFF41"
        ];

    for (var i = 0; i < pairs.length; i += 2)
    {
        var later = pairs[i],
            earlier = pairs[i + 1];

        [self assert:CPOrderedDescending equals:[later compare:earlier] message:@"compare: " + i];
        [self assert:CPOrderedAscending equals:[earlier compare:later] message:@"compare:, the other way round " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:0] message:@"no options " + i];
        [self assert:CPOrderedDescending equals:[later caseInsensitiveCompare:earlier] message:@"caseInsensitiveCompare: " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:CPCaseInsensitiveSearch] message:@"CPCaseInsensitiveSearch " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:CPNumericSearch] message:@"CPNumericSearch " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:CPDiacriticInsensitiveSearch] message:@"CPDiacriticInsensitiveSearch " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:CPLiteralSearch | CPCaseInsensitiveSearch] message:@"CPLiteralSearch | CPCaseInsensitiveSearch " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:CPLiteralSearch | CPDiacriticInsensitiveSearch] message:@"CPLiteralSearch | CPDiacriticInsensitiveSearch " + i];
        [self assert:CPOrderedDescending equals:[later compare:earlier options:0 range:CPMakeRange(0, later.length)] message:@"range: " + i];

        // Literally, a string is its UTF-16 code units.
        [self assert:CPOrderedAscending equals:[later compare:earlier options:CPLiteralSearch] message:@"CPLiteralSearch " + i];
        [self assert:CPOrderedAscending equals:[later compare:earlier options:CPLiteralSearch | CPNumericSearch] message:@"CPLiteralSearch | CPNumericSearch " + i];
    }

    [self assert:CPOrderedDescending equals:[@"A\uD83D\uDE00" compare:@"a\uFF41" options:CPCaseInsensitiveSearch]];
    [self assert:CPOrderedAscending equals:[@"A\uD83D\uDE00" compare:@"a\uFF41"]];

    // Where neither order is in question.
    [self assert:CPOrderedDescending equals:[@"\uD83D\uDE00" compare:@"\uD7FF"]];
    [self assert:CPOrderedDescending equals:[@"\uD83D\uDE00" compare:@"\uD7FF" options:CPLiteralSearch]];
    [self assert:CPOrderedAscending equals:[@"\uD83D\uDE00" compare:@"\uD83D\uDE01"]];
    [self assert:CPOrderedAscending equals:[@"\uD83D\uDE00x" compare:@"\uD83D\uDE00y"]];
    [self assert:CPOrderedAscending equals:[@"\uD83D\uDE00" compare:@"\uD83D\uDE00y"]];
    [self assert:CPOrderedSame equals:[@"\uD83D\uDE00\uFF41" compare:@"\uD83D\uDE00\uFF41"]];
    [self assert:CPOrderedAscending equals:[@"\uFF41" compare:@"\uFF42"]];
}

- (void)testCompareWithNil
{
    [self assert:CPOrderedDescending equals:[@"Objective-J" compare:nil]];
    [self assertThrows:function () { [@"Objective-J" compare:[CPNull null]] }];
}

- (void)testCompareNumerically
{
    // Each as -[NSString compare:options:] answers with NSNumericSearch.
    var cases = [
            [@"10.0", @"4.01", CPOrderedDescending],
            [@"Foo2.txt", @"Foo25.txt", CPOrderedAscending],
            [@"Foo25.txt", @"Foo7.txt", CPOrderedDescending],
            [@"007", @"7", CPOrderedSame],
            [@"7", @"007", CPOrderedSame],
            [@"a007b", @"a7b", CPOrderedSame],
            [@"a007b", @"a7c", CPOrderedAscending],
            [@"a01b", @"a1a", CPOrderedDescending],
            [@"abc", @"abd", CPOrderedAscending],
            [@"a1", @"a", CPOrderedDescending],
            [@"a", @"1", CPOrderedDescending],
            [@"12", @"12", CPOrderedSame],
            [@"1.5", @"1.10", CPOrderedAscending],
            [@"99999999999999999999999", @"100000000000000000000000", CPOrderedAscending],
            [@"x2y3", @"x2y10", CPOrderedAscending],
            [@"-5", @"-10", CPOrderedAscending],
            [@"", @"1", CPOrderedAscending],
            [@"2a", @"10", CPOrderedAscending],
            [@"a2", @"a 10", CPOrderedDescending],
            [@"01", @"1a", CPOrderedAscending]
        ];

    for (var i = 0; i < cases.length; i++)
        [self assert:cases[i][2] equals:[cases[i][0] compare:cases[i][1] options:CPNumericSearch] message:cases[i][0] + @" and " + cases[i][1]];

    // Without the option, as the characters are.
    [self assert:CPOrderedAscending equals:[@"10.0" compare:@"4.01"]];
    [self assert:CPOrderedAscending equals:[@"10.0" compare:@"4.01" options:CPCaseInsensitiveSearch]];

    // With the others.
    [self assert:CPOrderedDescending equals:[@"file10" compare:@"FILE9" options:CPNumericSearch | CPCaseInsensitiveSearch]];
    [self assert:CPOrderedAscending equals:[@"FILE9" compare:@"file10" options:CPNumericSearch | CPCaseInsensitiveSearch]];
    [self assert:CPOrderedDescending equals:[@"FILE9" compare:@"file10" options:CPCaseInsensitiveSearch]];
    [self assert:CPOrderedAscending equals:[@"r\u00e92" compare:@"re10" options:CPNumericSearch | CPDiacriticInsensitiveSearch]];
    [self assert:CPOrderedDescending equals:[@"x10y" compare:@"x9z" options:CPNumericSearch range:CPMakeRange(0, 3)]];
}

- (void)testStripDiacritics
{
    [self assert:[@"áa ée íi óo úu" stripDiacritics]  equals:@"aa ee ii oo uu"];
    [self assert:[@"ÁA ÉE ÍI ÓO ÚU" stripDiacritics]  equals:@"AA EE II OO UU"];
    [self assert:[@"Å Ã Ê í ö û" stripDiacritics]  equals:@"A A E i o u"];
}

- (void)testStringByReplacingCharactersInRange
{
    var testString = @"testString";

    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(0, 0) withString:@"NewCharacters"] equals:@"NewCharacterstestString"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(0, 10) withString:@"NewCharacters"] equals:@"NewCharacters"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(0, 1) withString:@"NewCharacters"] equals:@"NewCharactersestString"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(1, 0) withString:@"NewCharacters"] equals:@"tNewCharactersestString"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(5, 0) withString:@"NewCharacters"] equals:@"testSNewCharacterstring"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(5, 5) withString:@"NewCharacters"] equals:@"testSNewCharacters"];
    [self assert:[testString stringByReplacingCharactersInRange:CPMakeRange(9, 0) withString:@"NewCharacters"] equals:@"testStrinNewCharactersg"];
}

@end
