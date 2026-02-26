#ifndef CryptoHighway_Bridging_Header_h
#define CryptoHighway_Bridging_Header_h

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// UnityFrameworkListener protocol
__attribute__ ((visibility("default")))
@protocol UnityFrameworkListener<NSObject>
@optional
- (void)unityDidUnload:(NSNotification*)notification;
- (void)unityDidQuit:(NSNotification*)notification;
@end

// UnityFramework interface
__attribute__ ((visibility("default")))
@interface UnityFramework : NSObject

+ (UnityFramework*)getInstance;

- (id)appController;
- (void)setDataBundleId:(const char*)bundleId;
- (void)runEmbeddedWithArgc:(int)argc argv:(char*[])argv appLaunchOpts:(NSDictionary*)appLaunchOpts;
- (void)unloadApplication;
- (void)registerFrameworkListener:(id<UnityFrameworkListener>)obj;
- (void)unregisterFrameworkListener:(id<UnityFrameworkListener>)obj;
- (void)showUnityWindow;
- (void)pause:(bool)pause;
- (void)sendMessageToGOWithName:(const char*)goName functionName:(const char*)name message:(const char*)msg;

@end

#endif
