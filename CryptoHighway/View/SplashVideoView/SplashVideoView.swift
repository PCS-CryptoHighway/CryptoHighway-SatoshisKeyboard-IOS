import SwiftUI
import AVFoundation
import AVKit

struct SplashVideoView: View {
    let onFinished: () -> Void
    @State private var observed = false
    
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
                        NotificationCenter.default.addObserver(
                            forName: .AVPlayerItemDidPlayToEndTime,
                            object: player.currentItem,
                            queue: .main
                        ) { _ in
                            withAnimation(.easeInOut) { onFinished() }
                        }
                        observed = true
                    }
                }
        }
        .statusBar(hidden: true)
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
