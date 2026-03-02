import Foundation
import UIKit
import FirebaseAuth

#if !targetEnvironment(simulator)

class UnityBridge: NSObject {

    static let shared = UnityBridge()

    private var ufw: UnityFramework?
    private var isInitialized = false
    private var pendingScene: String?

    var onUnityHidden: (() -> Void)?

    override private init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleUnityMessage(_:)),
            name: NSNotification.Name("UnityMessageToApp"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleUnityMessage(_:)),
            name: NSNotification.Name("UnityMessageToSwift"),
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Public

    func launchMergeFall() {
        pendingScene = "MergeFall"

        if isInitialized {
            unityWindow?.isHidden = false
            ufw?.pause(false)
            ufw?.showUnityWindow()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self, let scene = self.pendingScene else { return }
                self.sendToUnity(gameObject: "SceneRouter", method: "LoadScene", message: scene)
            }
        } else {
            initializeUnity()
        }
    }

    func launchMineRift() {
        pendingScene = "MineRift"

        if isInitialized {
            unityWindow?.isHidden = false
            ufw?.pause(false)
            ufw?.showUnityWindow()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self, let scene = self.pendingScene else { return }
                self.sendToUnity(gameObject: "SceneRouter", method: "LoadScene", message: scene)
            }
        } else {
            initializeUnity()
        }
    }

    func hideUnity() {
        ufw?.pause(true)
        unityWindow?.isHidden = true
        onUnityHidden?()
    }

    // MARK: - Private
    private var unityWindow: UIWindow? {
        guard let ac = ufw?.appController() else { return nil }
        return (ac as AnyObject).value(forKey: "window") as? UIWindow
    }

    private func initializeUnity() {
        ufw = loadUnityFramework()
        ufw?.setDataBundleId("com.unity3d.framework")
        ufw?.register(self)
        ufw?.runEmbedded(
            withArgc: CommandLine.argc,
            argv: CommandLine.unsafeArgv,
            appLaunchOpts: nil
        )
        isInitialized = true
    }

    private func sendToUnity(gameObject: String, method: String, message: String) {
        gameObject.withCString { goPtr in
            method.withCString { methodPtr in
                message.withCString { msgPtr in
                    ufw?.sendMessageToGO(withName: goPtr, functionName: methodPtr, message: msgPtr)
                }
            }
        }
    }

    private func sendToken() {
        Auth.auth().currentUser?.getIDToken { [weak self] token, _ in
            guard let self, let token else { return }
            let userId = Auth.auth().currentUser?.uid ?? ""
            let json = "{\"idToken\":\"\(token)\",\"userId\":\"\(userId)\"}"
            DispatchQueue.main.async {
                self.sendToUnity(gameObject: "SceneRouter", method: "ReceiveToken", message: json)
            }
        }
    }

    @objc private func handleUnityMessage(_ notification: Notification) {
        guard let message = notification.userInfo?["message"] as? String else { return }

        if message.hasPrefix("ROUTER_AVAILABLE") {
            if let scene = pendingScene {
                sendToUnity(gameObject: "SceneRouter", method: "LoadScene", message: scene)
            }
        } else if message.hasPrefix("SCENE_READY") {
            sendToken()
        } else if message == "GAME_UNLOAD" {
            DispatchQueue.main.async { [weak self] in
                self?.hideUnity()
            }
        }
    }

    private func loadUnityFramework() -> UnityFramework? {
        let bundlePath = Bundle.main.bundlePath + "/Frameworks/UnityFramework.framework"
        guard let bundle = Bundle(path: bundlePath) else {
            print("UnityBridge: Framework bundle bulunamadı")
            return nil
        }
        if !bundle.isLoaded {
            bundle.load()
        }
        guard let instance = bundle.principalClass?.getInstance() else {
            print("UnityBridge: UnityFramework instance alınamadı")
            return nil
        }
        return instance
    }
}

// MARK: - UnityFrameworkListener
extension UnityBridge: UnityFrameworkListener {
    func unityDidUnload(_ notification: Notification!) {
        isInitialized = false
        ufw = nil
    }

    func unityDidQuit(_ notification: Notification!) {
        isInitialized = false
        ufw = nil
    }
}

#else

// MARK: - Simulator Stub
class UnityBridge: NSObject {
    static let shared = UnityBridge()
    var onUnityHidden: (() -> Void)?
    private override init() { super.init() }
    func launchMergeFall() {}
    func launchMineRift() {}
    func hideUnity() {}
}

#endif
