#import <Foundation/NSArray.h>
#import <Foundation/NSException.h>
#import <Foundation/NSObject.h>

/*
 * Focused probe for the private ___NSArray0__struct ABI.
 *
 * The Mach-O symbol is object storage, not an id pointer variable. Consumers
 * load the symbol address and send Objective-C messages directly to it, so this
 * probe intentionally casts &__NSArray0__struct to id.
 */
extern char __NSArray0__struct[] __asm__("___NSArray0__struct");

int main(void)
{
    id array = (id)&__NSArray0__struct;

    if (![array isKindOfClass:[NSArray class]])
        return 1;
    if ([array count] != 0)
        return 2;
    if ([array retain] != array)
        return 3;
    [array release];
    if ([array autorelease] != array)
        return 4;
    if ([array copy] != array)
        return 5;

    @try {
        [array objectAtIndex:0];
        return 6;
    } @catch (NSException *exception) {
        return [[exception name] isEqualToString:NSRangeException] ? 0 : 7;
    }
}
