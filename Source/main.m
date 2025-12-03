//
//  main.m
//  PatchUtil
//
//  Created by Larry Taylor on 11/14/25.
//

#import <Cocoa/Cocoa.h>

#import "LTLog.h"

int main(int argc, const char * argv[])
{
    int retVal;
    os_log_t log = os_log_create("com.larrymtaylor.PatchUtil", "Main");
    
    @try
    {
        retVal = NSApplicationMain(argc, argv);
    }
    @catch(NSException *e)
    {
        LTLog(log, LTLOG_NO_FILE, OS_LOG_TYPE_ERROR, @"%@ ", e.name);
        LTLog(log, LTLOG_NO_FILE, OS_LOG_TYPE_ERROR, @"Reason: %@ ", e.reason);
    }
    @finally
    {
    }
    
    return retVal;
}
