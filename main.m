#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>
#import <IOKit/hidsystem/IOHIDEventSystemClient.h>
#import <objc/message.h>
#import <dlfcn.h>

static const long long kDoNotDisturbKey = 0x10000009B;
static const long long kRawF6Key = 0x70000003F;
static const long long kF18Key = 0x70000006D;

static id client;
static NSArray *keyboards;
static float target = -1;
static CFAbsoluteTime lastSet;

static void applyMapping(BOOL add) {
    IOHIDEventSystemClientRef hid = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault);
    if (!hid) return;
    NSMutableArray *map = [NSMutableArray array];
    NSArray *current = CFBridgingRelease(IOHIDEventSystemClientCopyProperty(hid, CFSTR("UserKeyMapping")));
    if ([current isKindOfClass:[NSArray class]]) {
        for (NSDictionary *entry in current) {
            long long src = [entry[@"HIDKeyboardModifierMappingSrc"] longLongValue];
            if (src != kDoNotDisturbKey && src != kRawF6Key) [map addObject:entry];
        }
    }
    if (add) {
        [map addObject:@{@"HIDKeyboardModifierMappingSrc": @(kDoNotDisturbKey), @"HIDKeyboardModifierMappingDst": @(kF18Key)}];
        [map addObject:@{@"HIDKeyboardModifierMappingSrc": @(kRawF6Key), @"HIDKeyboardModifierMappingDst": @(kF18Key)}];
    }
    IOHIDEventSystemClientSetProperty(hid, CFSTR("UserKeyMapping"), (__bridge CFArrayRef)map);
    CFRelease(hid);
}

static BOOL mappingPresent(void) {
    IOHIDEventSystemClientRef hid = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault);
    if (!hid) return NO;
    NSArray *current = CFBridgingRelease(IOHIDEventSystemClientCopyProperty(hid, CFSTR("UserKeyMapping")));
    CFRelease(hid);
    if (![current isKindOfClass:[NSArray class]]) return NO;
    for (NSDictionary *entry in current) {
        if ([entry[@"HIDKeyboardModifierMappingSrc"] longLongValue] == kRawF6Key) return YES;
    }
    return NO;
}

static void mapAndVerify(void) {
    applyMapping(YES);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (!mappingPresent()) applyMapping(YES);
    });
}

static void toggleLight(void) {
    float (*get)(id, SEL, unsigned long long) = (void *)objc_msgSend;
    BOOL (*set)(id, SEL, float, int, BOOL, unsigned long long) = (void *)objc_msgSend;
    for (NSNumber *n in keyboards) {
        unsigned long long kid = n.unsignedLongLongValue;
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        float cur = (target >= 0 && now - lastSet < 1.0) ? target : get(client, @selector(brightnessForKeyboard:), kid);
        float next = cur > 0.001f ? 0.0f : 1.0f / 16.0f;
        target = next;
        lastSet = now;
        set(client, @selector(setBrightness:fadeSpeed:commit:forKeyboard:), next, 250, YES, kid);
    }
}

static OSStatus onHotKey(EventHandlerCallRef ref, EventRef event, void *data) {
    toggleLight();
    return noErr;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc > 1 && strcmp(argv[1], "--unmap") == 0) {
            applyMapping(NO);
            return 0;
        }
        dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW);
        client = [NSClassFromString(@"KeyboardBrightnessClient") new];
        if (!client) return 1;
        keyboards = ((id (*)(id, SEL))objc_msgSend)(client, @selector(copyKeyboardBacklightIDs));
        mapAndVerify();
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyProhibited];
        EventTypeSpec spec = {kEventClassKeyboard, kEventHotKeyPressed};
        InstallApplicationEventHandler(&onHotKey, 1, &spec, NULL, NULL);
        EventHotKeyRef hotKey;
        EventHotKeyID hotKeyID = {'f6lt', 1};
        RegisterEventHotKey(kVK_F18, 0, hotKeyID, GetApplicationEventTarget(), 0, &hotKey);
        [[[NSWorkspace sharedWorkspace] notificationCenter] addObserverForName:NSWorkspaceDidWakeNotification object:nil queue:nil usingBlock:^(NSNotification *note) { mapAndVerify(); }];
        [NSApp run];
    }
    return 0;
}
