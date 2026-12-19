//
// AppDelegate.m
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

#import "AppDelegate.h"

@interface AppDelegate ()

@property (strong) IBOutlet NSWindow *window;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Create a log object
    mLog = os_log_create("com.larrymtaylor.PatchUtil", "AppDelegate");
    
    // Set color
    [self.window setBackgroundColor:[NSColor colorWithSRGBRed:(61.0 / 255.0)
                                     green:(39.0 / 255.0) blue:(93.0 / 255.0)
                                     alpha:1.0]];

    // Initialize variables
    mWorkingDir = @"";
    mMode = D50_SYSEX_TO_BIN;
    mAppend = YES;
    mVersionCheck = nil;
    
    // Setup extension buttons
    [mAppendButton setState:NSControlStateValueOn];
    [mReplaceButton setState:NSControlStateValueOff];
    
    // Set up text box
    [mTextView setBackgroundColor:[NSColor colorWithSRGBRed:(61.0 / 255.0)
                                   green:(39.0 / 255.0) blue:(93.0 / 255.0)
                                   alpha:1.0]];
    [mTextView setString:@""];
}

- (void)applicationWillTerminate:(NSNotification *)aNotification
{
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender
{
    return YES;
}

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app
{
    return YES;
}

- (NSURL *)getFileURL
{
    // Set extension(s) and directory choice
    NSMutableArray *extensions = [[NSMutableArray alloc] init];
    bool allowDir = YES;
    
    switch (mMode)
    {
        case D50_SYSEX_TO_BIN:
            [extensions addObjectsFromArray:@[@"syx", @"SYX"]];
            break;
        case JD800_SYSEX_TO_BIN:
        case JD800_SYSEX_TO_SVD:
        case JD800_SYSEX_TO_SVZ:
        case JD800_SYSEX_TO_JD990_SYSEX:
            [extensions addObjectsFromArray:@[@"syx", @"SYX", @"mid", @"MID"]];
            break;
        case D50_BIN_TO_SYSEX:
        case JD800_BIN_TO_SYSEX:
        case JD800_BIN_TO_SVD:
        case JD800_BIN_TO_SVZ:
            [extensions addObjectsFromArray:@[@"bin", @"BIN"]];
            break;
        case JD800_SVD_TO_SYSEX:
        case JD800_SVD_TO_BIN:
        case JD800_SVD_TO_SVZ:
            [extensions addObjectsFromArray:@[@"svd", @"SVD"]];
            break;
        case JD800_SVZ_TO_SYSEX:
        case JD800_SVZ_TO_BIN:
        case JD800_SVZ_TO_SVD:
            [extensions addObjectsFromArray:@[@"svz", @"SVZ"]];
            break;
        case D50_LIST:
            [extensions addObjectsFromArray:@[@"syx", @"SYX", @"bin", @"BIN"]];
            allowDir = NO;
            break;
        case JD800_LIST:
        case JD800_LIST_VERBOSE:
            [extensions addObjectsFromArray:@[@"syx", @"SYX", @"bin", @"BIN",
                                              @"svd", @"SVD", @"svz", @"SVZ"]];
            allowDir = NO;
            break;
        case JD800_VERIFY:
            [extensions addObjectsFromArray:@[@"syx", @"SYX"]];
            allowDir = NO;
            break;
    }

    // Create and configure the file open dialog
    NSOpenPanel *openDlg = [NSOpenPanel openPanel];
    [openDlg setCanChooseFiles:YES];
    [openDlg setAllowsMultipleSelection:NO];
    [openDlg setAllowedFileTypes:extensions];
    [openDlg setCanChooseDirectories:allowDir];
    [openDlg setDirectoryURL:[NSURL URLWithString:mWorkingDir]];
    
    // Display the dialog, and if the OK button was pressed, process the file
    NSURL *fileURL = [[NSURL alloc] initWithString:@""];
    
    if ([openDlg runModal] == NSModalResponseOK)
    {
        fileURL = [[openDlg URLs] objectAtIndex:0];
        
        // Save path where we ended up for next time
        mWorkingDir = (NSMutableString *)[[fileURL lastPathComponent]
                      stringByDeletingLastPathComponent];
    }
   
    return fileURL;
}

- (IBAction)replace:(id)sender
{
    [mAppendButton setState:NSControlStateValueOff];
    [mReplaceButton setState:NSControlStateValueOn];
    mAppend = NO;
}

- (IBAction)append:(id)sender
{
    [mAppendButton setState:NSControlStateValueOn];
    [mReplaceButton setState:NSControlStateValueOff];
    mAppend = YES;
}

- (IBAction)setMode:(id)sender
{
    mMode = (eMode)[sender indexOfSelectedItem];
}

- (IBAction)selectFile:(id)sender
{
    [mTextView setString:@""];
    NSURL *fileURL = [self getFileURL];
    
    if ([[fileURL absoluteString] isEqualToString:@""] == YES)
    {
        return;
    }
    
    NSNumber *isDirectory;
    BOOL success = [fileURL getResourceValue:&isDirectory
                    forKey:NSURLIsDirectoryKey error:nil];

    if (success && [isDirectory boolValue])
    {
        NSDirectoryEnumerator *enumerator = [[NSFileManager defaultManager]
            enumeratorAtURL:[fileURL URLByResolvingSymlinksInPath]
            includingPropertiesForKeys:nil
            options:NSDirectoryEnumerationSkipsPackageDescendants
            errorHandler:nil];
        
        for (NSURL *url in enumerator)
        {
            if (([[[url lastPathComponent] pathExtension]
                 isEqualToString:@"syx"] == YES) ||
                ([[[url lastPathComponent] pathExtension]
                     isEqualToString:@"bin"] == YES) ||
                ([[[url lastPathComponent] pathExtension]
                     isEqualToString:@"svd"] == YES) ||
                ([[[url lastPathComponent] pathExtension]
                     isEqualToString:@"svz"] == YES))
            {
                [self processFile:url];
            }
        }
    }
    else
    {
        [self processFile:fileURL];
    }
}

- (IBAction)showABoutBox:(id)sender
{
    [[AboutWindowController defaultController].window orderFront:self];
}

- (IBAction)checkForUpdates:(id)sender
{
    if (mVersionCheck == nil)
    {
        mVersionCheck = [[LTVersionCheck alloc] init];
        NSBundle *appBundle = [NSBundle mainBundle];
        NSDictionary *appInfo = [appBundle infoDictionary];
        mAppVersion = [appInfo objectForKey:@"CFBundleShortVersionString"];
    }

    [mVersionCheck checkVersionForAppName:@"PatchUtil"
     withAppVersion:mAppVersion withLogHandle:mLog withLogFile:LTLOG_NO_FILE];
}

- (void)processFile:(NSURL *)url
{
    NSString *inputFile = [url path];
    NSString *inputPath = [inputFile stringByDeletingLastPathComponent];
    NSString *outputFileBase;
    
    if (mAppend == YES)
    {
        outputFileBase = inputFile;
    }
    else
    {
        outputFileBase = [inputFile stringByDeletingPathExtension];

    }
    
    NSString *outputFile = @"N/A";
    NSBundle *bundle = [NSBundle mainBundle];
    NSString *executable = nil;
    NSMutableArray *args = [[NSMutableArray alloc] init];
    
    switch (mMode)
    {
        case D50_SYSEX_TO_BIN:
            executable = [bundle pathForResource:@"d50binsyx" ofType:nil];
            outputFile =  [outputFileBase stringByAppendingString:@".bin"];
            [args addObjectsFromArray:@[@"-m", @"1", @"-i", inputFile,
                                        @"-o", outputFile]];
            break;
        case D50_BIN_TO_SYSEX:
            executable = [bundle pathForResource:@"d50binsyx" ofType:nil];
            outputFile =  [outputFileBase stringByAppendingString:@".syx"];
            [args addObjectsFromArray:@[@"-m", @"2", @"-i", inputFile,
                                        @"-o", outputFile]];
            break;
        case D50_LIST:
            executable = [bundle pathForResource:@"d50binsyx" ofType:nil];
            
            if ([[inputFile pathExtension] isEqualToString:@"syx"] == YES)
            {
                [args addObjectsFromArray:@[@"-m", @"3", @"-i", inputFile]];
            }
            else
            {
                [args addObjectsFromArray:@[@"-m", @"4", @"-i", inputFile]];
            }
            
            break;
        case JD800_SYSEX_TO_BIN:
        case JD800_SVD_TO_BIN:
        case JD800_SVZ_TO_BIN:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            outputFile = [outputFileBase stringByAppendingString:@".bin"];
            [args addObjectsFromArray:@[@"convert", @"bin", inputFile,
                                        outputFile]];
            break;
        case JD800_BIN_TO_SYSEX:
        case JD800_SVD_TO_SYSEX:
        case JD800_SVZ_TO_SYSEX:
        case JD800_SYSEX_TO_JD990_SYSEX:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            outputFile = [outputFileBase stringByAppendingString:@".syx"];
            [args addObjectsFromArray:@[@"convert", @"syx", inputFile,
                                        outputFile]];
            break;
        case JD800_SYSEX_TO_SVD:
        case JD800_BIN_TO_SVD:
        case JD800_SVZ_TO_SVD:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            outputFile =
                [inputPath stringByAppendingString:@"/JD08Backup.svd"];
            [args addObjectsFromArray:@[@"convert", @"svd", inputFile,
                                        outputFile]];
            break;
        case JD800_SYSEX_TO_SVZ:
        case JD800_BIN_TO_SVZ:
        case JD800_SVD_TO_SVZ:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            outputFile = [outputFileBase stringByAppendingString:@".svz"];
            [args addObjectsFromArray:@[@"convert", @"svz", inputFile,
                                        outputFile]];
            break;
        case JD800_LIST:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            [args addObjectsFromArray:@[@"list", inputFile]];
            break;
        case JD800_LIST_VERBOSE:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            [args addObjectsFromArray:@[@"list-verbose", inputFile]];
            break;
        case JD800_VERIFY:
            executable = [bundle pathForResource:@"jdtools" ofType:nil];
            [args addObjectsFromArray:@[@"verify", inputFile]];
            break;
    }

    NSTask *task = [[NSTask alloc] init];
    [task setLaunchPath:executable];
    [task setArguments:args];
    NSPipe *pipe = [NSPipe pipe];
    [task setStandardOutput:pipe];
    [task setStandardError:pipe];
    mTaskResult = nil;
    
    pipe.fileHandleForReading.readabilityHandler =
        ^(NSFileHandle *h)
    {
        self->mTaskResult = [h readDataToEndOfFile];
        [h closeFile];
    };
    
    [task launch];
    [task waitUntilExit];

    unsigned char *result = (unsigned char *)[mTaskResult bytes];
    
    if (result != nil)
    {
        [mTextView setString:[NSString stringWithFormat:
         @"Input file: %@\nOutput file: %@\n\n%s",
         inputFile, outputFile, result]];
    }
}

@end
