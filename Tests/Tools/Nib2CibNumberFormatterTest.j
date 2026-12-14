@import <Foundation/Foundation.j>
@import "../../Tools/nib2cib/NSNumberFormatter.j"

/*
    What a nib holds of a number formatter: its attributes, as ibtool
    writes them, under NS.attributes.
*/
@implementation Nib2CibNumberFormatterCoder : CPCoder
{
    CPDictionary attributes @accessors;
}

- (id)decodeObjectForKey:(CPString)aKey
{
    return aKey === @"NS.attributes" ? attributes : nil;
}

@end

@implementation Nib2CibNumberFormatterTest : OJTestCase
{
}

- (CPNumberFormatter)formatterWithAttributes:(CPDictionary)attributes
{
    var coder = [Nib2CibNumberFormatterCoder new];

    // ibtool writes these for every formatter.
    var all = @{
            @"numberStyle": 0,
            @"usesGroupingSeparator": NO,
            @"generatesDecimalNumbers": NO,
            @"minimumFractionDigits": 0,
            @"maximumFractionDigits": 0,
            @"roundingMode": 4,
        };

    [all addEntriesFromDictionary:attributes];
    [coder setAttributes:all];

    var formatter = [[NSNumberFormatter alloc] initWithCoder:coder];

    // nib2cib archives what it has read; the cib is what an application gets.
    return [CPKeyedUnarchiver unarchiveObjectWithData:[CPKeyedArchiver archivedDataWithRootObject:formatter]];
}

- (void)testDecimalFormatterWithoutFraction
{
    // <numberFormatter numberStyle="decimal" maximumFractionDigits="0"/>
    var formatter = [self formatterWithAttributes:@{ @"numberStyle": 1, @"usesGroupingSeparator": YES }];

    [self assert:CPNumberFormatter equals:[formatter class]];
    [self assert:CPNumberFormatterDecimalStyle equals:[formatter numberStyle]];
    [self assert:0 equals:[formatter maximumFractionDigits]];
    [self assertFalse:[formatter generatesDecimalNumbers]];
    [self assert:@"61,000" equals:[formatter stringFromNumber:61000.5]];
    [self assertFalse:[[formatter numberFromString:@"12"] isKindOfClass:CPDecimalNumber]];
}

- (void)testFractionDigitsRoundingAndDecimalNumbers
{
    var formatter = [self formatterWithAttributes:@{
            @"numberStyle": 1,
            @"generatesDecimalNumbers": YES,
            @"minimumFractionDigits": 2,
            @"maximumFractionDigits": 4,
            @"roundingMode": 6,
            @"minimum": 1,
            @"maximum": 99.5,
        }];

    [self assert:2 equals:[formatter minimumFractionDigits]];
    [self assert:4 equals:[formatter maximumFractionDigits]];
    [self assertTrue:[formatter generatesDecimalNumbers]];
    [self assert:CPNumberFormatterRoundHalfUp equals:[formatter roundingMode]];
    [self assert:1 equals:[formatter minimum]];
    [self assert:99.5 equals:[formatter maximum]];
    [self assert:CPDecimalNumber equals:[[formatter numberFromString:@"12.5"] class]];

    // usesGroupingSeparator is off: no separators.
    [self assert:@"61000.50" equals:[formatter stringFromNumber:61000.5]];
    [self assert:@"0.1235" equals:[formatter stringFromNumber:[CPDecimalNumber decimalNumberWithString:@"0.12345"]]];
}

- (void)testRoundingModes
{
    var modes = [CPNumberFormatterRoundCeiling, CPNumberFormatterRoundFloor, CPNumberFormatterRoundDown, CPNumberFormatterRoundUp,
                 CPNumberFormatterRoundHalfEven, CPNumberFormatterRoundHalfDown, CPNumberFormatterRoundHalfUp];

    for (var i = 0; i < modes.length; i++)
        [self assert:modes[i] equals:[[self formatterWithAttributes:@{ @"roundingMode": i }] roundingMode] message:@"rounding mode " + i];
}

- (void)testGroupingSeparatorAndCurrency
{
    var formatter = [self formatterWithAttributes:@{
            @"numberStyle": 2,
            @"usesGroupingSeparator": YES,
            @"groupingSeparator": @" ",
            @"currencyCode": @"EUR",
            @"currencySymbol": @"E",
            @"minimumFractionDigits": 2,
            @"maximumFractionDigits": 2,
        }];

    [self assert:CPNumberFormatterCurrencyStyle equals:[formatter numberStyle]];
    [self assert:@" " equals:[formatter groupingSeparator]];
    [self assert:@"EUR" equals:[formatter currencyCode]];
    [self assert:@"E" equals:[formatter currencySymbol]];
    [self assert:@"E61 000.50" equals:[formatter stringFromNumber:61000.5]];
}

- (void)testFormatterWithoutStyle
{
    var formatter = [self formatterWithAttributes:@{}];

    [self assert:CPNumberFormatterNoStyle equals:[formatter numberStyle]];
    [self assertFalse:[formatter generatesDecimalNumbers]];
    [self assert:nil equals:[formatter minimum]];
    [self assert:nil equals:[formatter maximum]];
}

@end
