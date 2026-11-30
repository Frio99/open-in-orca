#import "Launcher.h"
#include <unistd.h>

NSString *const OrcaBundleID = @"com.stablyai.orca";
NSString *const OrcaAgent = @"claude";

NSString *L(NSString *zh, NSString *en) {
  return [NSLocale.preferredLanguages.firstObject hasPrefix:@"zh"] ? zh : en;
}

NSURL *FindOrcaApp(void) {
  for (NSRunningApplication *app in [NSRunningApplication runningApplicationsWithBundleIdentifier:OrcaBundleID]) {
    if (app.bundleURL) return app.bundleURL;
  }
  return [NSWorkspace.sharedWorkspace URLForApplicationWithBundleIdentifier:OrcaBundleID];
}

NSArray<NSString *> *FoldersOnly(NSArray<NSURL *> *urls) {
  NSMutableArray *folders = [NSMutableArray array];
  for (NSURL *url in urls) {
    BOOL isDir = NO;
    if (url.isFileURL && [NSFileManager.defaultManager fileExistsAtPath:url.path isDirectory:&isDir] && isDir) {
      [folders addObject:url.path];
    }
  }
  return folders;
}

NSString *OrcaCLI(NSURL *app) {
  NSString *path = [app.path stringByAppendingPathComponent:@"Contents/Resources/bin/orca"];
  return [NSFileManager.defaultManager isExecutableFileAtPath:path] ? path : nil;
}

NSString *RunOrca(NSString *cli, NSArray<NSString *> *args) {
  NSTask *task = [NSTask new];
  task.executableURL = [NSURL fileURLWithPath:cli];
  task.arguments = args;
  NSMutableDictionary *env = [NSProcessInfo.processInfo.environment mutableCopy];
  // Never hand off to the CLI of whatever Orca session this button happens to run under.
  [env removeObjectsForKeys:@[ @"ORCA_CLI_COMMAND", @"ORCA_CLI_HANDOFF" ]];
  char tmp[PATH_MAX];
  size_t n = confstr(_CS_DARWIN_USER_TEMP_DIR, tmp, sizeof tmp);
  if (n > 0 && n <= sizeof tmp) env[@"TMPDIR"] = @(tmp);
  task.environment = env;
  NSPipe *pipe = [NSPipe pipe];
  task.standardOutput = pipe;
  task.standardError = pipe;
  task.standardInput = NSFileHandle.fileHandleWithNullDevice;
  NSError *error = nil;
  if (![task launchAndReturnError:&error]) return error.localizedDescription ?: @"launch failed";
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{
    if (task.running) [task terminate];
  });
  NSData *out = [pipe.fileHandleForReading readDataToEndOfFile];
  [task waitUntilExit];
  if (task.terminationStatus == 0) return nil;
  NSString *text = [[NSString alloc] initWithData:out encoding:NSUTF8StringEncoding] ?: @"";
  NSString *line = [[text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]
                    componentsSeparatedByString:@"\n"].firstObject;
  return line.length ? line : L(@"Orca 没有响应。", @"Orca did not respond.");
}

NSString *OpenFolder(NSString *cli, NSString *folder, int attempts, NSTimeInterval delay) {
  BOOL isDir = NO;
  NSString *git = [folder stringByAppendingPathComponent:@".git"];
  NSString *kind = [NSFileManager.defaultManager fileExistsAtPath:git isDirectory:&isDir] && isDir ? @"git" : @"folder";

  // Adding the same path again returns the same project, so this is safe to retry while Orca starts.
  NSString *last = nil;
  for (int i = 0; i < attempts; i++) {
    if (i > 0) [NSThread sleepForTimeInterval:delay];
    last = RunOrca(cli, @[ @"repo", @"add", @"--path", folder, @"--kind", kind, @"--json" ]);
    if (!last) break;
  }
  if (last) return last;

  // Adding does not unhide. Show a hidden project again, like reopening an archived one;
  // a visible project also succeeds, and a failure here should not block opening the chat.
  RunOrca(cli, @[ @"repo", @"unhide", @"--repo", [@"path:" stringByAppendingString:folder], @"--json" ]);

  // Never retried: a second launch would open a second chat.
  return RunOrca(cli, @[ @"agent", @"launch", @"--agent", OrcaAgent, @"--worktree",
                         [@"path:" stringByAppendingString:folder], @"--focus", @"--json" ]);
}
