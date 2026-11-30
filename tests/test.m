#import "../src/Launcher.h"
#include <sys/stat.h>

static int passed, failed;
static void check(BOOL ok, const char *name) {
  ok ? passed++ : failed++;
  printf("%s %s\n", ok ? "ok  " : "FAIL", name);
}

static void put(NSString *path, NSString *text) {
  [NSFileManager.defaultManager createDirectoryAtPath:path.stringByDeletingLastPathComponent
                          withIntermediateDirectories:YES attributes:nil error:nil];
  [text writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
  chmod(path.fileSystemRepresentation, 0755);
}

static NSString *get(NSString *path) {
  return [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil] ?: @"";
}

static NSArray<NSString *> *lines(NSString *path) {
  NSString *s = [get(path) stringByTrimmingCharactersInSet:NSCharacterSet.newlineCharacterSet];
  return s.length ? [s componentsSeparatedByString:@"\n"] : @[];
}

int main(int argc, char **argv) {
  @autoreleasepool {
    if (argc < 2) return 2;
    NSString *t = @(argv[1]);
    NSString *log = [t stringByAppendingPathComponent:@"log"];
    NSFileManager *fm = NSFileManager.defaultManager;

    // A fake app laid out like Orca.app. Each call logs its arguments, one per field.
    NSString *appPath = [t stringByAppendingPathComponent:@"Any Where/Orca (Beta).app"];
    NSString *cli = [appPath stringByAppendingPathComponent:@"Contents/Resources/bin/orca"];
    NSString *mode = [t stringByAppendingPathComponent:@"mode"];
    put(cli, [NSString stringWithFormat:
      @"#!/bin/sh\n"
       "out=\"handoff=${ORCA_CLI_COMMAND:-none}\"; for a in \"$@\"; do out=\"$out|$a\"; done\n"
       "echo \"$out\" >> '%@'\n"
       "m=$(cat '%@' 2>/dev/null)\n"
       "case \"$m:$1\" in\n"
       "  late:repo) [ $(grep -c '|repo|' '%@') -ge 4 ] || { echo 'Orca is not running' >&2; exit 1; } ;;\n"
       "  down:repo) echo 'Orca is not running' >&2; echo 'stack' >&2; exit 1 ;;\n"
       "  badlaunch:agent) echo 'No such workspace' >&2; exit 1 ;;\n"
       "  badunhide:repo) [ \"$2\" = unhide ] && { echo 'unknown command' >&2; exit 1; } ;;\n"
       "esac\n"
       "exit 0\n", log, mode, log]);

    check(OrcaCLI([NSURL fileURLWithPath:appPath]) != nil, "finds the CLI inside the app, wherever it is");
    check(OrcaCLI([NSURL fileURLWithPath:t]) == nil, "incomplete app gives no CLI");
    NSString *cliPath = OrcaCLI([NSURL fileURLWithPath:appPath]);

    NSString *f = [t stringByAppendingPathComponent:@"带 空格/it's & \"quoted\" $(touch nope) `id`"];
    [fm createDirectoryAtPath:f withIntermediateDirectories:YES attributes:nil error:nil];
    setenv("ORCA_CLI_COMMAND", "/somewhere/else/orca", 1);

    check(!OpenFolder(cliPath, f, 1, 0), "opens a plain folder");
    NSArray *l = lines(log);
    check(l.count == 3, "three calls: add, unhide, launch");
    check(l.count == 3 && [l[0] isEqualToString:[NSString stringWithFormat:@"handoff=none|repo|add|--path|%@|--kind|folder|--json", f]],
          "adds as a folder project, special characters untouched");
    check(l.count == 3 && [l[1] isEqualToString:[NSString stringWithFormat:@"handoff=none|repo|unhide|--repo|path:%@|--json", f]],
          "shows the project again if it was hidden");
    check(l.count == 3 && [l[2] isEqualToString:[NSString stringWithFormat:@"handoff=none|agent|launch|--agent|claude|--worktree|path:%@|--focus|--json", f]],
          "starts one claude chat in it and focuses it");
    check(![fm fileExistsAtPath:[t stringByAppendingPathComponent:@"nope"]], "no shell expansion of the folder name");

    [fm removeItemAtPath:log error:nil];
    NSString *repo = [t stringByAppendingPathComponent:@"repo"];
    [fm createDirectoryAtPath:[repo stringByAppendingPathComponent:@".git"] withIntermediateDirectories:YES attributes:nil error:nil];
    check(!OpenFolder(cliPath, repo, 1, 0) && [lines(log).firstObject containsString:@"|--kind|git|"], "a folder with .git is added as git");

    [fm removeItemAtPath:log error:nil];
    put(mode, @"late");
    check(!OpenFolder(cliPath, f, 6, 0.01), "retries adding while Orca starts");
    l = lines(log);
    check(l.count == 6 && [l.lastObject containsString:@"|agent|launch|"] && [get(log) componentsSeparatedByString:@"|agent|"].count == 2,
          "launches exactly once after it is up");

    [fm removeItemAtPath:log error:nil];
    put(mode, @"down");
    NSString *err = OpenFolder(cliPath, f, 2, 0.01);
    check([err isEqualToString:@"Orca is not running"], "reports only the first error line");
    check(![get(log) containsString:@"|agent|"], "never launches when the project could not be added");

    [fm removeItemAtPath:log error:nil];
    put(mode, @"badlaunch");
    err = OpenFolder(cliPath, f, 5, 0.01);
    check([err isEqualToString:@"No such workspace"], "launch errors are reported");
    check([lines(log) count] == 3, "a failed launch is not retried");

    [fm removeItemAtPath:log error:nil];
    put(mode, @"badunhide");
    check(!OpenFolder(cliPath, f, 1, 0) && [lines(log).lastObject containsString:@"|agent|launch|"],
          "an older Orca without unhide still opens the chat");

    NSString *file = [t stringByAppendingPathComponent:@"file.txt"];
    put(file, @"x");
    NSArray *only = FoldersOnly(@[ [NSURL fileURLWithPath:file], [NSURL fileURLWithPath:t],
                                   [NSURL URLWithString:@"https://example.com"] ]);
    check(only.count == 1 && [only[0] isEqualToString:t], "keeps folders, drops files and links");

    printf("passed=%d failed=%d\n", passed, failed);
    return failed ? 1 : 0;
  }
}
