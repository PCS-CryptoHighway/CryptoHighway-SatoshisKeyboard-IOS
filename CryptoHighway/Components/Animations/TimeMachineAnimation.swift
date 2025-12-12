//
//  TimeMachineAnimation.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Lottie
import SwiftUI

struct TimeMachineAnimation: View {
    var finish: () -> Void = {}
    var pageTitle: String = "TimeMachine"
    var body: some View {
        ZStack {
            Color.clear
                .ignoresSafeArea()
            LottieView(animation: .named("TimeMachine"))
                .playbackMode(.playing(.toProgress(1, loopMode: .loop)))
                .animationDidFinish { completed in
                    finish()
                }
                .frame(width: normalizeWidth(136), height: normalizeWidth(136))
                .overlay(alignment: .center) {
                    PageTitle(
                        title: pageTitle,
                        fontSize: 19,
                        colors: [.colorPrimary2, .colorTextDark],
                        horizontal: true
                    )
                }
        }
    }
}

#Preview {
    TimeMachineAnimation()
}
