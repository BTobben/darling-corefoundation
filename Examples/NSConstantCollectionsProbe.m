/*
 * Focused probe for compiler-emitted NSConstantArray and
 * NSConstantDictionary storage.
 *
 * Apple's constant collection ABI is:
 *   NSConstantArray:      isa, uint64_t count, const id *objects
 *   NSConstantDictionary: isa, uintptr_t hashOptions, uintptr_t count,
 *                         const id *keys, const id *objects
 *   ___NSDictionary0__struct: isa
 * On i386 the NSConstantArray count remains a 64-bit field at offset 4;
 * NSConstantDictionary uses pointer-width hashOptions/count fields, so its count
 * is at offset 8 on i386 and offset 16 on x86_64.
 */

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

extern char __NSDictionary0__struct[] __asm__("___NSDictionary0__struct");
extern id __NSDictionary0__;

#if __LP64__
typedef unsigned long ProbeUIntPtr;
#else
typedef unsigned int ProbeUIntPtr;
#endif

typedef struct {
    Class isa;
    unsigned long long count;
    const id *objects;
} ProbeConstantArray;

typedef struct {
    Class isa;
    ProbeUIntPtr hashOptions;
    ProbeUIntPtr count;
    const id *keys;
    const id *objects;
} ProbeConstantDictionary;

static int failures = 0;

static void expect(BOOL condition, NSString *message)
{
    if (!condition)
    {
        NSLog(@"FAIL: %@", message);
        failures++;
    }
}

static void probeArray(void)
{
    static const id objects[] = {@"one", @"two"};
    ProbeConstantArray storage = {Nil, 2, objects};
    storage.isa = objc_getClass("NSConstantArray");
    id array = (id)&storage;

    expect([array isKindOfClass:[NSArray class]], @"NSConstantArray is an NSArray");
    expect([array count] == 2, @"NSConstantArray count");
    expect([[array objectAtIndex:0] isEqual:@"one"], @"first array element");
    expect([[array objectAtIndex:1] isEqual:@"two"], @"second array element");

    BOOL raised = NO;
    @try { [array objectAtIndex:2]; }
    @catch (NSException *exception) { raised = [[exception name] isEqual:NSRangeException]; }
    expect(raised, @"out-of-range array access raises NSRangeException");

    NSMutableArray *enumerated = [NSMutableArray array];
    for (id object in array)
        [enumerated addObject:object];
    expect([enumerated isEqualToArray:@[@"one", @"two"]], @"array enumeration");

    expect([array retain] == array, @"array retain returns self");
    [array release];
    expect([array autorelease] == array, @"array autorelease returns self");
    expect([array copy] == array, @"array copy returns self");
}

static void probeDictionary(void)
{
    static const id keys[] = {@"key", @"second"};
    static const id objects[] = {@"value", @"item"};
    ProbeConstantDictionary storage = {Nil, 0, 2, keys, objects};
    storage.isa = objc_getClass("NSConstantDictionary");
    id dictionary = (id)&storage;

    expect([dictionary isKindOfClass:[NSDictionary class]], @"NSConstantDictionary is an NSDictionary");
    expect([dictionary count] == 2, @"NSConstantDictionary count");
    expect([[dictionary objectForKey:@"key"] isEqual:@"value"], @"first dictionary value");
    expect([[dictionary objectForKey:@"second"] isEqual:@"item"], @"second dictionary value");
    expect([dictionary objectForKey:@"missing"] == nil, @"missing dictionary key returns nil");

    NSMutableSet *enumerated = [NSMutableSet set];
    for (id key in dictionary)
        [enumerated addObject:key];
    expect([enumerated isEqualToSet:[NSSet setWithObjects:@"key", @"second", nil]], @"dictionary key enumeration");

    expect([dictionary retain] == dictionary, @"dictionary retain returns self");
    [dictionary release];
    expect([dictionary autorelease] == dictionary, @"dictionary autorelease returns self");
    expect([dictionary copy] == dictionary, @"dictionary copy returns self");
}

static void probeEmptyDictionaryStruct(void)
{
    id dictionary = (id)&__NSDictionary0__struct;

    expect([dictionary isKindOfClass:[NSDictionary class]], @"___NSDictionary0__struct is an NSDictionary");
    expect([dictionary count] == 0, @"___NSDictionary0__struct count");
    expect([dictionary objectForKey:@"missing"] == nil, @"empty dictionary objectForKey: returns nil");

    BOOL sawKey = NO;
    for (id key in dictionary)
    {
        (void)key;
        sawKey = YES;
    }
    expect(!sawKey, @"empty dictionary key enumeration");

    expect([dictionary retain] == dictionary, @"empty dictionary retain returns self");
    [dictionary release];
    expect([dictionary autorelease] == dictionary, @"empty dictionary autorelease returns self");
    expect([dictionary copy] == dictionary, @"empty dictionary copy returns self");

    if (__NSDictionary0__ != nil)
    {
        expect(__NSDictionary0__ == dictionary, @"__NSDictionary0__ points to ___NSDictionary0__struct");
    }
}

int main(void)
{
    @autoreleasepool
    {
        probeArray();
        probeDictionary();
        probeEmptyDictionaryStruct();
    }

    return failures == 0 ? 0 : 1;
}
