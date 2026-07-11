#include <CoreFoundation/CoreFoundation.h>

/*
 * Temporary Darling/Codex experiment.
 * Minimal ABI-compatible CoreFoundation URL/resource constants for Chromium/Electron.
 */

#define CF_COMPAT_EXPORT __attribute__((visibility("default")))

CF_COMPAT_EXPORT const CFStringRef NSURLContentTypeKey = CFSTR("NSURLContentTypeKey");
