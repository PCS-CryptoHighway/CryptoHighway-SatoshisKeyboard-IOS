#import <Foundation/Foundation.h>

extern "C" {

void sendMessageToMobileApp(const char* message) {
    NSString *msg = [NSString stringWithUTF8String:message ?: ""];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            postNotificationName:@"UnityMessageToApp"
            object:nil
            userInfo:@{@"message": msg}];
    });
}

void sendMessageToSwift(const char* message) {
    NSString *msg = [NSString stringWithUTF8String:message ?: ""];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            postNotificationName:@"UnityMessageToSwift"
            object:nil
            userInfo:@{@"message": msg}];
    });
}

}
