#import "demo_target.h"

#import <sys/sysctl.h>

static NSString *SystemValue(const char *name)
{
    size_t size = 0;
    if (sysctlbyname(name, NULL, &size, NULL, 0) != 0 || size < 2) {
        return @"";
    }

    NSMutableData *data = [NSMutableData dataWithLength:size];
    if (sysctlbyname(name, data.mutableBytes, &size, NULL, 0) != 0) {
        return @"";
    }
    return [NSString stringWithUTF8String:data.bytes] ?: @"";
}

RCDemoTarget RCDemoCurrentTarget(NSString **machineOut, NSString **buildOut)
{
    NSString *machine = SystemValue("hw.machine");
    NSString *build = SystemValue("kern.osversion");
    if (machineOut) *machineOut = machine;
    if (buildOut) *buildOut = build;

    if ([machine isEqualToString:@"iPhone12,8"] &&
        [build isEqualToString:@"24B156"]) {
        return RCDemoTargetLegacy24B156;
    }
    if ([machine isEqualToString:@"iPhone19,4"] &&
        [build isEqualToString:@"24A94425"]) {
        return RCDemoTargetDuo24A94425;
    }
    if ([machine isEqualToString:@"iPhone19,2"] &&
        [build isEqualToString:@"24A446"]) {
        return RCDemoTargetX1Phone24A446;
    }
    if (([machine isEqualToString:@"iPhone18,1"] ||
         [machine isEqualToString:@"iPhone18,2"]) &&
        [build isEqualToString:@"24B156"]) {
        // Shared 24B156 kernelcache. Reuses the X1 (RunDuo) RemoteCall path;
        // the exact-build offsets are selected in offsets_24a94425.h.
        return RCDemoTargetX1Phone24A446;
    }
    return RCDemoTargetUnsupported;
}
