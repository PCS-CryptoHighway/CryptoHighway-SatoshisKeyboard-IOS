#import <Foundation/Foundation.h>

// __attribute__((used)) linker'ın Release modda dead-strip etmesini engeller.
// Bu fonksiyonlar Unity tarafından dlsym/DllImport ile çağrılır — Swift'ten
// doğrudan referans olmadığı için linker normalde siler.

__attribute__((used, visibility("default")))
void sendMessageToMobileApp(const char* message) {
    NSString *msg = [NSString stringWithUTF8String:message ?: ""];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            postNotificationName:@"UnityMessageToApp"
            object:nil
            userInfo:@{@"message": msg}];
    });
}

__attribute__((used, visibility("default")))
void sendMessageToSwift(const char* message) {
    NSString *msg = [NSString stringWithUTF8String:message ?: ""];
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            postNotificationName:@"UnityMessageToSwift"
            object:nil
            userInfo:@{@"message": msg}];
    });
}
