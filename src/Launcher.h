#import <Cocoa/Cocoa.h>

extern NSString *const OrcaBundleID;
extern NSString *const OrcaAgent;

/// Chinese when the user's first preferred language is Chinese, otherwise English.
NSString *L(NSString *zh, NSString *en);

NSURL *FindOrcaApp(void);
NSArray<NSString *> *FoldersOnly(NSArray<NSURL *> *urls);

/// The `orca` command bundled in the app, or nil when the app is incomplete.
NSString *OrcaCLI(NSURL *app);

/// Runs the CLI once. Returns nil on success, otherwise the first line of its output.
NSString *RunOrca(NSString *cli, NSArray<NSString *> *args);

/// Adds the folder as a project (retrying while Orca starts), shows it again if hidden, then starts one chat in it.
/// Returns nil on success, otherwise the error.
NSString *OpenFolder(NSString *cli, NSString *folder, int attempts, NSTimeInterval delay);
