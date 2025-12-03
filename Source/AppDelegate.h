//
//  AppDelegate.h
//  PatchUtil

#import <Cocoa/Cocoa.h>

#import "LTLog.h"
#import "AboutWindowController.h"

// This order must match the popup order
typedef enum
{
    D50_SYSEX_TO_BIN,
    D50_BIN_TO_SYSEX,
    D50_LIST,
    JD800_SYSEX_TO_BIN,
    JD800_SYSEX_TO_SVD,
    JD800_SYSEX_TO_SVZ,
    JD800_SYSEX_TO_JD990_SYSEX,
    JD800_BIN_TO_SYSEX,
    JD800_BIN_TO_SVD,
    JD800_BIN_TO_SVZ,
    JD800_SVD_TO_SYSEX,
    JD800_SVD_TO_BIN,
    JD800_SVD_TO_SVZ,
    JD800_SVZ_TO_SYSEX,
    JD800_SVZ_TO_BIN,
    JD800_SVZ_TO_SVD,
    JD800_LIST,
    JD800_LIST_VERBOSE,
    JD800_VERIFY
} eMode;

@interface AppDelegate : NSObject <NSApplicationDelegate>
{
    // Variables
    eMode mMode;
    NSString *mWorkingDir;
    NSData *mTaskResult;
    bool mAppend;
    
    // GUI references
    IBOutlet NSTextView *mTextView;
    IBOutlet NSButton *mAppendButton;
    IBOutlet NSButton *mReplaceButton;
    
    // For logging
    os_log_t mLog;
}

- (IBAction)showABoutBox:(id)sender;
- (IBAction)selectFile:(id)sender;
- (IBAction)setMode:(id)sender;
- (IBAction)append:(id)sender;
- (IBAction)replace:(id)sender;

@end

