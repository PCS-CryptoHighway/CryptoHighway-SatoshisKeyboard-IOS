import Foundation
import UIKit
import FirebaseAuth

#if !targetEnvironment(simulator)

class UnityBridge: NSObject {

    static let shared = UnityBridge()

    private var ufw: UnityFramework?
    private var isInitialized = false
    private var isInitializing = false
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
        // Framework bundle'ını önceden yükle (runEmbedded çağırmadan)
        preloadFramework()
    }

    /// Framework binary'sini belleğe yükler ama Unity'yi başlatmaz.
    /// İlk launch'ta ağır disk I/O'yu önceden halleder.
    private func preloadFramework() {
        let bundlePath = Bundle.main.bundlePath + "/Frameworks/UnityFramework.framework"
        guard let bundle = Bundle(path: bundlePath) else {
            print("UnityBridge [preload]: Framework bundle bulunamadı: \(bundlePath)")
            return
        }
        if !bundle.isLoaded {
            bundle.load()
        }
        // Data artık framework içinde değil, main bundle'da
        let dataPath = Bundle.main.bundlePath + "/Data"
        let dataExists = FileManager.default.fileExists(atPath: dataPath)
        print("UnityBridge [preload]: Bundle loaded=\(bundle.isLoaded), Data exists=\(dataExists) (main bundle)")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Public

    /// App launch sırasında çağrılır. Unity'yi başlatır ve hemen pause/hide yapar.
    /// Watchdog app launch'ta ~20s tolerans verir (normal kullanımda ~5s).
    func warmUp() {
        guard !isInitialized, !isInitializing else { return }
        initializeUnity()
        if isInitialized {
            ufw?.pause(true)
            unityWindow?.isHidden = true
            print("UnityBridge: warmUp tamamlandı, Unity paused & hidden")
        }
    }

    func launchMergeFall() {
        launchScene("MergeFall")
    }

    func launchMineRift() {
        launchScene("MineRift")
    }

    private func launchScene(_ scene: String) {
        pendingScene = scene

        if isInitialized {
            showUnityAndLoadScene()
        } else {
            // warmUp henüz çağrılmadıysa fallback olarak burada başlat
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.initializeUnity()
                if self.isInitialized {
                    self.showUnityAndLoadScene()
                }
            }
        }
    }

    private func showUnityAndLoadScene() {
        // Unity'nin penceresini uygulamanın UIWindowScene'ine bağla.
        // Unity UIWindow(frame:) ile pencere oluşturur — scene-based lifecycle'da
        // scene'siz pencere görüntülenemez ve Unity kendini kapatır.
        attachUnityWindowToScene()

        unityWindow?.isHidden = false
        ufw?.pause(false)
        ufw?.showUnityWindow()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self, let scene = self.pendingScene else { return }
            self.sendToUnity(gameObject: "SceneRouter", method: "LoadScene", message: scene)
        }
    }

    /// Unity'nin UIWindow'unu aktif UIWindowScene'e bağlar.
    private func attachUnityWindowToScene() {
        guard let unityWin = unityWindow else {
            print("UnityBridge: Unity window bulunamadı, scene ataması yapılamıyor")
            return
        }
        if unityWin.windowScene == nil {
            if let activeScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
                ?? UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first
            {
                unityWin.windowScene = activeScene
                print("UnityBridge: Unity window → UIWindowScene bağlandı")
            } else {
                print("UnityBridge: Aktif UIWindowScene bulunamadı!")
            }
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
        guard !isInitializing, !isInitialized else { return }
        isInitializing = true

        ufw = loadUnityFramework()
        guard let ufw else {
            print("UnityBridge: Framework yüklenemedi, init iptal.")
            isInitializing = false
            return
        }
        ufw.setDataBundleId("com.pcs.cryptohighway")
        ufw.register(self)

        let argc = CommandLine.argc
        let argv = CommandLine.unsafeArgv
        let launchOpts = AppDelegate.savedLaunchOptions

        print("UnityBridge: runEmbedded başlıyor (argc=\(argc), launchOpts=\(launchOpts != nil ? "set" : "nil"))")

        ufw.runEmbedded(
            withArgc: argc,
            argv: argv,
            appLaunchOpts: launchOpts
        )
        isInitialized = true
        isInitializing = false
        print("UnityBridge: runEmbedded tamamlandı")

        // runEmbedded sonrası Unity penceresini hemen scene'e bağla
        attachUnityWindowToScene()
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
