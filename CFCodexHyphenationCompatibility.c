#include <CoreFoundation/CoreFoundation.h>

/*
 * Temporary Darling/Codex experiment.
 * macOS hyphenation API shims for Chromium/Electron.
 */

#define CF_COMPAT_EXPORT __attribute__((visibility("default"), used))

CF_COMPAT_EXPORT Boolean CFStringIsHyphenationAvailableForLocale(CFLocaleRef locale) {
    return false;
}

CF_COMPAT_EXPORT CFIndex CFStringGetHyphenationLocationBeforeIndex(
    CFStringRef string,
    CFIndex location,
    CFRange limitRange,
    CFOptionFlags options,
    CFLocaleRef locale,
    UTF32Char *character
) {
    if (character) {
        *character = 0;
    }
    return kCFNotFound;
}
