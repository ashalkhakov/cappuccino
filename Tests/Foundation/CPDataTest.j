@import <Foundation/CPArray.j>
@import <Foundation/CPData.j>
@import <Foundation/CPDictionary.j>
@import <Foundation/CPKeyedArchiver.j>
@import <Foundation/CPKeyedUnarchiver.j>
@import <Foundation/CPNumber.j>

@global require;

@implementation CPDataTest : OJTestCase
{
}

- (void)testPlistObjects
{
    var string = @"Hello World",
        data = [CPData dataWithPlistObject:string];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;S;11;Hello World"];
    [self assert:[data plistObject] equals:@"Hello World"];

    data = [CPData dataWithRawString:@"280NPLIST;1.0;S;11;Hello World"];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;S;11;Hello World"];
    [self assert:[data plistObject] equals:@"Hello World"];

    var array = [0, 1.0, "Two"];

    data = [CPData dataWithPlistObject:array];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;A;d;1;0d;1;1S;3;TwoE;"];
    [self assert:[data plistObject] equals:array];

    data = [CPData dataWithRawString:@"280NPLIST;1.0;A;d;1;0d;1;1S;3;TwoE;"];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;A;d;1;0d;1;1S;3;TwoE;"];
    [self assert:[[data plistObject] isEqual:array] equals:true];

    var dictionary = [CPDictionary dictionaryWithObject:array forKey:@"array"];

    data = [CPData dataWithPlistObject:dictionary];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;D;K;5;arrayA;d;1;0d;1;1S;3;TwoE;E;"];
    [self assert:[data plistObject] equals:dictionary];

    data = [CPData dataWithRawString:@"280NPLIST;1.0;D;K;5;arrayA;d;1;0d;1;1S;3;TwoE;E;"];

    [self assert:[data rawString] equals:@"280NPLIST;1.0;D;K;5;arrayA;d;1;0d;1;1S;3;TwoE;E;"];
    [self assert:[[data plistObject] isEqual:dictionary] equals:true];

    [self assertNull:[data JSONObject]];
}

- (void)testJSONObjects
{
    var object = { first: { one:1 }, second: { two:2 } },
        data = [CPData dataWithJSONObject:object];

    [self assert:[data rawString] equals:JSON.stringify(object)];
    [self assert:[data JSONObject] equals:object];

    [self assertNull:[data plistObject]];

    data = [CPData dataWithRawString:"{\"first\":{\"one\":1},\"second\":{\"two\":2}}"];

    [self assert:[data rawString] equals:JSON.stringify(object)];
    [self assertNoThrow:function () { require("assert").deepEqual([data JSONObject], object); }];

    [self assertNull:[data plistObject]];
}

- (void)test_CPData_accessors
{
    var rawString = "cappuccino",
        bytes = [99, 97, 112, 112, 117, 99, 99, 105, 110, 111],
        base64 = "Y2FwcHVjY2lubw==";

    var data = [CPData dataWithBase64:base64];
    [self assert:rawString equals:[data rawString]];

    data = [CPData dataWithBase64:base64];
    [self assert:bytes equals:[data bytes]];

    data = [CPData dataWithBase64:base64];
    [self assert:base64 equals:[data base64]];


    data = [CPData dataWithRawString:rawString];
    [self assert:rawString equals:[data rawString]];

    data = [CPData dataWithRawString:rawString];
    [self assert:bytes equals:[data bytes]];

    data = [CPData dataWithRawString:rawString];
    [self assert:base64 equals:[data base64]];

    data = [CPData dataWithBytes:bytes];
    [self assert:rawString equals:[data rawString]];

    data = [CPData dataWithBytes:bytes];
    [self assert:bytes equals:[data bytes]];

    data = [CPData dataWithBytes:bytes];
    [self assert:base64 equals:[data base64]];
}

- (void)testIsEqualToData
{
    var data = [CPData dataWithBytes:[1, 2, 255]],
        same = [CPData dataWithBytes:[1, 2, 255]],
        other = [CPData dataWithBytes:[1, 2, 254]];

    [self assertTrue:[data isEqualToData:same]];
    [self assertFalse:[data isEqualToData:other]];
    [self assertFalse:[data isEqualToData:nil]];

    // Equal data are equal objects, so a collection finds one by another.
    [self assertTrue:[data isEqual:same]];
    [self assertFalse:[data isEqual:other]];
    [self assertFalse:[data isEqual:@"\u0001\u0002\u00ff"]];
    [self assert:@{ @"hash": data } equals:@{ @"hash": same }];
    [self assertTrue:[[CPData dataWithRawString:@"abc"] isEqual:[CPData dataWithBytes:[97, 98, 99]]]];
}

- (void)testEmptyData
{
    var makers = [
            function() { return [CPData data]; },
            function() { return [[CPData alloc] init]; },
            function() { return [CPData dataWithBase64:@""]; },
            function() { return [CPData dataWithRawString:@""]; },
            function() { return [CPData dataWithBytes:[]]; }
        ];

    for (var i = 0; i < makers.length; i++)
    {
        var message = @"empty data " + i;

        [self assert:0 equals:[makers[i]() length] message:message];
        [self assert:@"" equals:[makers[i]() rawString] message:message];
        [self assert:[] equals:[makers[i]() bytes] message:message];
        [self assert:@"" equals:[makers[i]() base64] message:message];

        // And one after the other, of the same data.
        var data = makers[i]();

        [self assert:@"" equals:[data base64] message:message];
        [self assert:[] equals:[data bytes] message:message];
        [self assert:@"" equals:[data rawString] message:message];
        [self assert:0 equals:[data length] message:message];
    }
}

- (void)testFalsyJSONObjects
{
    [self assert:@"0" equals:[[CPData dataWithJSONObject:0] rawString]];
    [self assert:@"false" equals:[[CPData dataWithJSONObject:false] rawString]];
    [self assert:@"\"\"" equals:[[CPData dataWithJSONObject:@""] rawString]];
}

- (void)testSettingContentsReplacesEarlierContents
{
    var data = [CPData dataWithJSONObject:{ one: 1 }];

    [self assert:@"{\"one\":1}" equals:[data rawString]];

    [data setRawString:@"[2]"];

    [self assert:@"[2]" equals:[data rawString]];
    [self assert:[2] equals:[data JSONObject] message:@"the JSON object is the new string's"];
    [self assert:[91, 50, 93] equals:[data bytes]];
    [self assert:@"WzJd" equals:[data base64]];

    [data setJSONObject:{ three: 3 }];

    [self assert:@"{\"three\":3}" equals:[data rawString] message:@"the string is the new JSON object's"];
    [self assert:[data rawString].length equals:[[data bytes] count] message:@"the bytes are the new JSON object's"];

    [data setPlistObject:@"Hello World"];

    [self assert:@"280NPLIST;1.0;S;11;Hello World" equals:[data rawString] message:@"the string is the new property list's"];
}

- (void)testAskingBytesAndBase64KeepsContents
{
    // What a string holds beyond a byte a character is not in its base64 form: asking for it must not replace the string.
    var string = @"caf\u00e9 \u20ac",
        data = [CPData dataWithRawString:string];

    [data bytes];
    [data base64];

    [self assert:string equals:[data rawString]];

    data = [CPData dataWithPlistObject:[1, 2]];

    [data base64];
    [data bytes];

    [self assert:[1, 2] equals:[data plistObject]];
}

- (void)testArchiving
{
    var bytes = [0, 1, 2, 97, 98, 255],
        data = [CPData dataWithBytes:bytes],
        unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:data]];

    [self assertTrue:[unarchived isKindOfClass:[CPData class]]];
    [self assert:bytes equals:[unarchived bytes]];

    // Not only bytes: a string's characters are kept as they are.
    data = [CPData dataWithRawString:@"café ✓"];
    unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:data]];

    [self assert:@"café ✓" equals:[unarchived rawString]];

    data = [CPData dataWithRawString:@""];
    unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:data]];

    [self assert:@"" equals:[unarchived rawString]];
    [self assert:0 equals:[unarchived length]];
}

- (void)testArchivingInsideAnotherObject
{
    var plist = @{ @"array": [0, 1.0, "Two"] },
        dictionary = @{ @"hash": [CPData dataWithBase64:@"Y2FwcHVjY2lubw=="], @"plist": [CPData dataWithPlistObject:plist] },
        unarchived = [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:dictionary]];

    [self assert:@"cappuccino" equals:[[unarchived objectForKey:@"hash"] rawString]];
    [self assert:plist equals:[[unarchived objectForKey:@"plist"] plistObject]];
}

@end
