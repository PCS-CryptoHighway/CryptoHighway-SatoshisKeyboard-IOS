//
//  FloatingPlusButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//

import SwiftUI

struct FloatingPlusButton: View {
    var color: Color = .colorPrimary1
    var action: () -> Void = {}

    var body: some View {
        Button {
            action()
        } label: {
            Image("PlusIcon")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(.colorBackgroundDark)
                .background(
                    Circle()
                        .frame(
                            width: normalizeWidth(40),
                            height: normalizeWidth(40)
                        )
                        .foregroundStyle(color)
                )
        }

    }
}

struct Wave: Shape {
    var offset: Angle
    var percent: Double

    var animatableData: Double {
        get { percent }
        set { percent = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let waveHeight = 0.05 * height
        let yOffset =
            CGFloat(1 - percent) * (height + 2 * waveHeight) - waveHeight
        let startAngle = offset

        path.move(to: CGPoint(x: 0, y: yOffset))

        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let sine = sin(startAngle.radians + relativeX * 2 * .pi)
            let y = yOffset + waveHeight * sine
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        return path
    }
}

struct FireButton: View {
    var color: Color = .colorPrimary2
    var action: () -> Void = {}

    let totalSteps: Int = 10

    @State private var isCoolingDown = false
    @State private var fillProgress: Double = 0.0
    @State private var currentStep: Int = 0
    @State private var waveOffset = Angle(degrees: 0)

    // Popup Label States
    @State private var showPopup = false
    @State private var popupOpacity: Double = 0.0
    @State private var popupOffset: CGFloat = -20

    var body: some View {
        Button {
            handleTap()
        } label: {
            Text(currentStep != 0 ? "\(currentStep)X" : "")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 40, height: 30)
                .background(
                    ZStack {
                        Image(systemName: "flame.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .foregroundStyle(color.opacity(0.3))

                        Wave(offset: waveOffset, percent: fillProgress)
                            .fill(color)
                            .frame(width: 50, height: 50)
                            .mask(
                                Image(systemName: "flame.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)
                            )
                    }
                )
        }
        .overlay(alignment: .top) {
            if showPopup {
                Text("+$1")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.colorPrimary1)
                    .fixedSize()
                    .offset(y: popupOffset)
                    .opacity(popupOpacity)
                    .allowsHitTesting(false)
            }
        }
        .disabled(isCoolingDown)
        .onAppear {
            withAnimation(
                .linear(duration: 1.5).repeatForever(autoreverses: false)
            ) {
                self.waveOffset = Angle(degrees: 360)
            }
        }
    }

    func handleTap() {
        isCoolingDown = true

        if currentStep < totalSteps {
            currentStep += 1
        }

        let newProgress = Double(currentStep) / Double(totalSteps)

        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            fillProgress = newProgress
        }

        if currentStep >= totalSteps {

            showPopup = true
            popupOffset = -30
            popupOpacity = 1.0

            withAnimation(.easeOut(duration: 1.0)) {
                popupOffset = -60
                popupOpacity = 0.0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                showPopup = false
            }

            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    fillProgress = 0.0
                    currentStep = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isCoolingDown = false
                }
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isCoolingDown = false
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        FireButton(action: { print("Yandı!") })
    }
}
