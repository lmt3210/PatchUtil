//
// AppDelegate.h
// 
// Copyright (c) 2025-2026 Larry M. Taylor
//
// This software is provided 'as-is', without any express or implied
// warranty. In no event will the authors be held liable for any damages
// arising from the use of this software. Permission is granted to anyone to
// use this software for any purpose, including commercial applications, and to
// to alter it and redistribute it freely, subject to 
// the following restrictions:
//
// 1. The origin of this software must not be misrepresented; you must not
//    claim that you wrote the original software. If you use this software
//    in a product, an acknowledgment in the product documentation would be
//    appreciated but is not required.
// 2. Altered source versions must be plainly marked as such, and must not be
//    misrepresented as being the original software.
// 3. This notice may not be removed or altered from any source
//

#import <Cocoa/Cocoa.h>

#import "LTVersionCheck.h"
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
    
    // For version check
    LTVersionCheck *mVersionCheck;
    NSString *mAppVersion;

    // For logging
    os_log_t mLog;
}

- (IBAction)checkForUpdates:(id)sender;
- (IBAction)showABoutBox:(id)sender;
- (IBAction)selectFile:(id)sender;
- (IBAction)setMode:(id)sender;
- (IBAction)append:(id)sender;
- (IBAction)replace:(id)sender;

@end

