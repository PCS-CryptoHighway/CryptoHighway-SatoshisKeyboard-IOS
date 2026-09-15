import SwiftUI
import AVFoundation
import AVKit

struct SplashVideoView: View {
    let onFinished: () -> Void
    @State private var observed = false
    /// Tek-atış kapanış — hem bildirim hem watchdog buradan geçer, ikisi
    /// birden ateşlerse `onFinished` İKİ KEZ çağrılmaz.
    @State private var finished = false
    /// Gözlemci token'ı — kaldırılmazsa uygulama ömrü boyunca yaşar.
    @State private var endToken: NSObjectProtocol?

    /// SONSUZ SPLASH KAPISI (2026-08-12 doğrulama turu).
    ///
    /// Bu ekranın TEK çıkışı `.AVPlayerItemDidPlayToEndTime` bildirimiydi.
    /// Item `.failed` olursa (bozuk/eksik asset, decode hatası) o bildirim
    /// HİÇ gelmez ve `AppCoordinator:280`in kapısı (`isVideoFinished &&
    /// isDataFetchFinished`) asla açılmaz.
    ///
    /// Kimi vurur: YALNIZ DÖNEN oyuncu. Yeni/çıkış yapmış oyuncu bağışık,
    /// çünkü `AppCoordinator:313` `startAuthFlow` kapıyı elle kapatıyor.
    /// Yani oturumu açık, geri gelen oyuncu — en değerli oyuncu — donmuş bir
    /// splash'ta kalır ve uygulamayı öldürmekten başka çıkışı olmaz.
    ///
    /// Emsal repoda: `SignIn.swift:126-131` / `GuestEntryView.swift:163-170`
    /// `armGateWatchdog`. Süre videonun kendi uzunluğundan cömertçe uzun;
    /// normal akışta ASLA ateşlenmez, yalnız kilidi açar.
    private static let watchdogSeconds: TimeInterval = 8
    
    private let player: AVPlayer = {
        // FIX (audit HIGH): force-unwrap idi → v3.mp4 asset'ten düşerse/yeniden adlandırılırsa
        // uygulama AÇILIŞTA crash ederdi. Güvenli unwrap: yoksa boş player (splash sessizce geçer).
        guard let url = Bundle.main.url(forResource: "v3", withExtension: "mp4") else {
            return AVPlayer()
        }
        let p = AVPlayer(url: url)
        p.isMuted = false                    // gerekirse true
        p.actionAtItemEnd = .pause
        return p
    }()

    var body: some View {
        ZStack {
            FillingVideoPlayer(player: player)
                .ignoresSafeArea()
                .onAppear {
                    player.seek(to: .zero)
                    player.play()
                    // Bildirimle videonun bittiğini yakala (bir kere ekle)
                    if !observed {
                        endToken = NotificationCenter.default.addObserver(
                            forName: .AVPlayerItemDidPlayToEndTime,
                            object: player.currentItem,
                            queue: .main
                        ) { _ in
                            finish()
                        }
                        observed = true
                    }
                    // Watchdog — bildirim hiç gelmezse kapıyı açan tek atış.
                    DispatchQueue.main.asyncAfter(deadline: .now() + Self.watchdogSeconds) {
                        finish()
                    }
                }
                .onDisappear {
                    // Token tutulmazsa gözlemci uygulama ömrü boyunca yaşardı.
                    if let endToken {
                        NotificationCenter.default.removeObserver(endToken)
                    }
                    player.pause()
                }
        }
        .statusBar(hidden: true)
    }

    /// Tek-atış: hangi yol önce varırsa kapıyı o açar, ikincisi sessiz düşer.
    private func finish() {
        guard !finished else { return }
        finished = true
        withAnimation(RDLMotion.honest(.easeInOut)) { onFinished() }
    }
}

// Ekranı tam doldurmak için videoGravity = .resizeAspectFill kullanan temsilci
struct FillingVideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = false
        controller.videoGravity = .resizeAspectFill
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        if uiViewController.player !== player {
            uiViewController.player = player
        }
        uiViewController.videoGravity = .resizeAspectFill
        uiViewController.showsPlaybackControls = false
    }
}
