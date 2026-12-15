/*
 * _CPFunctionExpression.j
 *
 * Created by cacaodev.
 * Copyright 2010.
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 * Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public
 * License along with this library; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

@import "CPArray.j"
@import "CPDate.j"
@import "CPDictionary.j"
@import "CPException.j"
@import "CPNumber.j"
@import "CPString.j"
@import "_CPExpression.j"

@implementation _CPFunctionExpression : CPExpression
{
    CPExpression    _operand @accessors(getter=operand);
    SEL             _selector;
    CPArray         _arguments @accessors(getter=arguments);
    int             _argc;
    int             _maxargs;
}

- (id)initWithSelector:(SEL)aSelector arguments:(CPArray)parameters
{
    var target = [CPPredicateUtilities class];

    // The function was from:substract: here: an expression made with that name is the function Cocoa has.
    if (CPStringFromSelector(aSelector) === @"from:substract:")
        aSelector = @selector(from:subtract:);

    if (![target respondsToSelector:aSelector])
        [CPException raise:CPInvalidArgumentException reason:@"Unknown function implementation: " + aSelector];

    var operand = [CPExpression expressionForConstantValue:target];
    return [self initWithTarget:operand selector:aSelector arguments:parameters];
}

- (id)initWithTarget:(CPExpression)operand selector:(SEL)aSelector arguments:(CPArray)parameters
{
    return [self initWithTarget:operand selector:aSelector arguments:parameters type:CPFunctionExpressionType];
}

- (id)initWithTarget:(CPExpression)operand selector:(SEL)aSelector arguments:(CPArray)parameters type:(int)type
{
    self = [super initWithExpressionType:type];

    if (self)
    {
        // Cocoa doc: "This method throws an exception immediately if the selector is unknown"
        // but operand's value (the target) may be resolved only at runtime.
        _selector = aSelector;
        _operand = operand;
        _arguments = parameters;
        _argc = [parameters count];
        _maxargs = [[CPStringFromSelector(_selector) componentsSeparatedByString:@":"] count] - 1;
    }
    return self;
}

- (BOOL)isEqual:(id)object
{
    if (self === object)
        return YES;

    if (object == nil || object.isa !== self.isa || ![[object _function] isEqual:_selector] || ![[object operand] isEqual:_operand] || ![[object arguments] isEqualToArray:_arguments])
        return NO;

    return YES;
}

- (CPString)_function // OBJJ preprocessor does not like function as a method
{
    return CPStringFromSelector(_selector);
}

- (CPString)function
{
    return [self _function];
}

- (id)expressionValueWithObject:(id)object context:(CPDictionary)context
{
    var target = [_operand expressionValueWithObject:object context:context],
        objj_args = [target, _selector],
        i = 0;

    for (; i < _argc; i++)
    {
        var arg = [_arguments[i] expressionValueWithObject:object context:context];
        objj_args.push(arg);
    }

    // If we have too much arguments, concatenate remaining args on the last one.
    if (_argc > _maxargs)
    {
        var r = MAX(_maxargs + 1, 2);
        objj_args = objj_args.slice(0, r).concat([objj_args.slice(r)]);
    }

    return objj_msgSend.apply(this, objj_args);
}

- (CPString)description
{
    var result = "";
    if ([_operand isEqual:[CPExpression expressionForConstantValue:[CPPredicateUtilities class]]])
        result += CPStringFromSelector(_selector) + "(";
    else
    {
        result += "FUNCTION(";
        result += _operand ? [_operand description] + ", ":"";
        result += _selector ? "\"" + CPStringFromSelector(_selector) + "\"" + (_argc > 0 ? " , " : "") : "";
    }

    for (var i = 0; i < _argc; i++)
        result = result + [_arguments[i] description] + ((i + 1 < _argc) ? ", " : "");

    result += ")";

    return result ;
}

- (CPExpression)_expressionWithSubstitutionVariables:(CPDictionary)variables
{
    var operand = [[self operand] _expressionWithSubstitutionVariables:variables],
        args = [_arguments arrayByApplyingBlock:function(arg)
        {
            return [arg _expressionWithSubstitutionVariables:variables];
        }];

    return [CPExpression expressionForFunction:operand selectorName:[self _function] arguments:args];
}

@end

var CPSelectorNameKey   = @"CPSelectorName",
    CPArgumentsKey      = @"CPArguments",
    CPOperandKey        = @"CPOperand",
    CPExpressionTypeKey = @"CPExpressionType";

@implementation _CPFunctionExpression (CPCoding)

- (id)initWithCoder:(CPCoder)coder
{
    var type = [coder decodeIntForKey:CPExpressionTypeKey],
        operand = [coder decodeObjectForKey:CPOperandKey],
        selector = CPSelectorFromString([coder decodeObjectForKey:CPSelectorNameKey]),
        parameters = [coder decodeObjectForKey:CPArgumentsKey];

    return [self initWithTarget:operand selector:selector arguments:parameters type:type];
}

- (void)encodeWithCoder:(CPCoder)coder
{
    [coder encodeObject:[self _function] forKey:CPSelectorNameKey];
    [coder encodeObject:_arguments forKey:CPArgumentsKey];
    [coder encodeObject:_operand forKey:CPOperandKey];
    [coder encodeInt:_type forKey:CPExpressionTypeKey];
}

@end

// What a function computes with: a number object, a CPDecimalNumber, is not a JavaScript
// number, and + would join its text to the other operand's. As in Cocoa, where the functions
// compute with doubles, it is taken by its value.
var CPPredicateNumber = function(aNumber)
{
    if (aNumber !== null && typeof aNumber === "object" && aNumber.isa && [aNumber isKindOfClass:[CPNumber class]])
        return [aNumber doubleValue];

    return aNumber;
};

var CPPredicateNumbers = function(numbers)
{
    var count = numbers.length,
        values = new Array(count);

    while (count--)
        values[count] = CPPredicateNumber(numbers[count]);

    return values;
};

// Built-in functions
@implementation CPPredicateUtilities : CPObject
{
}

+ (float)sum:(CPArray)parameters
{
    var sum = 0,
        count = parameters.length;

    while (count--)
        sum += CPPredicateNumber(parameters[count]);

    return sum;
}

+ (float)count:(CPArray)parameters
{
    return [parameters count];
}

+ (float)min:(CPArray)parameters
{
    var values = CPPredicateNumbers(parameters),
        count = values.length,
        min = values[0];

    // Compared as what they are: Array's sort() compares the texts, and "10" is before "9".
    while (count-- > 1)
        if ([values[count] compare:min] === CPOrderedAscending)
            min = values[count];

    return min;
}

+ (float)max:(CPArray)parameters
{
    var values = CPPredicateNumbers(parameters),
        count = values.length,
        max = values[0];

    while (count-- > 1)
        if ([values[count] compare:max] === CPOrderedDescending)
            max = values[count];

    return max;
}

+ (float)average:(CPArray)parameters
{
    return [self sum:parameters] / parameters.length;
}

+ (id)first:(CPArray)parameters
{
    return parameters[0];
}

+ (id)last:(CPArray)parameters
{
    return parameters[parameters.length - 1];
}

+ (id)fromObject:(id)object index:(id)anIndex
{
    if ([object isKindOfClass:[CPDictionary class]])
        return [object objectForKey:anIndex];
    else if ([object isKindOfClass:[CPArray class]])
        return [object objectAtIndex:anIndex];

    [CPException raise:CPInvalidArgumentException reason:@"object[#] requires a CPDictionary or CPArray"];
}

+ (float)add:(int)n to:(int)m
{
    return CPPredicateNumber(n) + CPPredicateNumber(m);
}

+ (float)from:(int)n subtract:(int)m
{
    return CPPredicateNumber(n) - CPPredicateNumber(m);
}

// The name from:subtract: had, kept for the code and the archives that use it.
+ (float)from:(int)n substract:(int)m
{
    return [self from:n subtract:m];
}

+ (float)multiply:(float)n by:(int)m
{
    return CPPredicateNumber(n) * CPPredicateNumber(m);
}

+ (float)divide:(float)n by:(float)m
{
    return CPPredicateNumber(n) / CPPredicateNumber(m);
}

+ (float)sqrt:(float)n
{
    return SQRT(CPPredicateNumber(n));
}

+ (float)raise:(float)num to:(int)power
{
    return POW(CPPredicateNumber(num), CPPredicateNumber(power));
}

+ (float)abs:(float)num
{
    return ABS(CPPredicateNumber(num));
}

+ (CPDate)now:(id)_
{
    return [CPDate date];
}

+ (float)ln:(float)num
{
    return LN10(num);
}

+ (float)exp:(float)num
{
    return EXP(CPPredicateNumber(num));
}

+ (float)ceiling:(float)num
{
    return CEIL(CPPredicateNumber(num));
}

+ (int)random:(int)num
{
    return ROUND(RAND() * CPPredicateNumber(num));
}

+ (int)modulus:(int)n by:(int)m
{
    return CPPredicateNumber(n) % CPPredicateNumber(m);
}

+ (float)chs:(int)num
{
    return -CPPredicateNumber(num);
}

+ (CPString)uppercase:(CPString)aString
{
    if (aString == nil || ![aString isKindOfClass:[CPString class]])
        [CPException raise:CPInvalidArgumentException reason:@"Can't uppercase non-string"];

    return [aString uppercaseString];
}

+ (CPString)lowercase:(CPString)aString
{
    if (aString == nil || ![aString isKindOfClass:[CPString class]])
        [CPException raise:CPInvalidArgumentException reason:@"Can't lowercase non-string"];

    return [aString lowercaseString];
}

@end
