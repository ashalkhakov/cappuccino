@import <Foundation/CPNumber.j>
@import <Foundation/CPDecimal.j>
@import <Foundation/CPDecimalNumber.j>

@implementation CPNumberTest : OJTestCase

- (void)testCompareWithNil
{
    [self assertThrows:function () { [34 compare:nil] }];
}

- (void)testCompareWithCPNull
{
    [self assertThrows:function () { [34 compare:[CPNull null]] }];
}

- (void)testIntValue
{
    /*
    For reference:

        [[NSNumber numberWithDouble:3.1] intValue]: 3
        [[NSNumber numberWithDouble:3.9] intValue]: 3
        [[NSNumber numberWithDouble:-3.1] intValue]: -3
        [[NSNumber numberWithDouble:-3.9] intValue]: -3
        [[NSNumber numberWithDouble:3.1] integerValue]: 3
        [[NSNumber numberWithDouble:3.9] integerValue]: 3
        [[NSNumber numberWithDouble:-3.1] integerValue]: -3
        [[NSNumber numberWithDouble:-3.9] integerValue]: -3
    */

    var testStrings = [
//            [090,   90],   // Removed cause Rhino does not support numbers starting with '0'
            [-1,      -1],
            [3.1415,   3],
            [3.5415,   3],
            [-3.1415, -3],
            [-3.5415, -3],
            [2.7183,   2],
            [-0,       0],
            [00,       0],
            [-00,      0],
            [+001,     1],
        ];

    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] shortValue] equals:testStrings[i][1]];
    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] intValue] equals:testStrings[i][1]];
    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] longValue] equals:testStrings[i][1]];
    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] longLongValue] equals:testStrings[i][1]];
    for (var i = 0; i < testStrings.length; i++)
        [self assert:[testStrings[i][0] integerValue] equals:testStrings[i][1]];
}

- (void)testDecimalValue
{
    // Each as NSDecimalString() writes -[NSNumber decimalValue].
    var cases = [
            [0, @"0"],
            [1, @"1"],
            [-7, @"-7"],
            [42, @"42"],
            [0.1, @"0.1"],
            [1.5, @"1.5"],
            [-2.25, @"-2.25"],
            [1e21, @"1000000000000000000000"],
            [1.5e-7, @"0.00000015"],
            [123456789012345, @"123456789012345"],
            [YES, @"1"],
            [NO, @"0"],
            [[CPNumber numberWithInt:5], @"5"],
            [[CPNumber numberWithDouble:2.5], @"2.5"]
        ];

    for (var i = 0; i < cases.length; i++)
        [self assert:cases[i][1] equals:CPDecimalString([cases[i][0] decimalValue], nil) message:@"decimal value of " + cases[i][0]];

    [self assertTrue:CPDecimalIsNotANumber([NaN decimalValue]) message:@"not a number is not a decimal number"];

    [self assert:[CPDecimalNumber decimalNumberWithString:@"4.01"] equals:[CPDecimalNumber decimalNumberWithDecimal:[4.01 decimalValue]]];
    [self assert:CPOrderedSame equals:[[CPDecimalNumber decimalNumberWithDecimal:[10 decimalValue]] compare:[CPDecimalNumber decimalNumberWithString:@"10.0"]]];

    // A decimal number's own is unchanged.
    [self assert:@"1.25" equals:CPDecimalString([[CPDecimalNumber decimalNumberWithString:@"1.25"] decimalValue], nil)];
}

@end
