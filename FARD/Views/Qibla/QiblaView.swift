//
//  QiblaView.swift
//  FARD
//

import SwiftUI
import UIKit

/// The qibla screen: a compass that turns with the phone, and one short
/// line that says which way to turn.
struct QiblaView: View {
    let onClose: () -> Void

    @State private var compass = CompassService()
    @Environment(\.openURL) private var openURL

    /// How far the phone still has to turn; nil while something is unknown.
    private var turn: Double? {
        guard let heading = compass.heading, let qibla = compass.qibla else { return nil }
        return QiblaCalculator.turn(from: heading, to: qibla)
    }

    /// Within 5 degrees counts as facing the qibla.
    private var isAligned: Bool { turn.map { abs($0) <= 5 } ?? false }

    var body: some View {
        VStack(spacing: 24) {
            topBar
            Spacer()
            if let qibla = compass.qibla {
                QiblaDial(heading: compass.heading ?? 0, qibla: qibla, isAligned: isAligned)
                VStack(spacing: 8) {
                    guidance
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(isAligned ? AppColors.accent : AppColors.primaryText)
                    Text("qibla.degrees \(Int(qibla.rounded()))")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.mutedText)
                }
            } else if compass.isLocationDenied {
                deniedNote
            } else {
                ProgressView("qibla.locating")
                    .tint(AppColors.accent)
                    .foregroundStyle(AppColors.mutedText)
            }
            Spacer()
            Text(compass.needsCalibration ? "qibla.calibrate" : "qibla.note")
                .font(.footnote)
                .foregroundStyle(AppColors.mutedText)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background.ignoresSafeArea())
        // A tap in the hand when the phone reaches the qibla.
        .sensoryFeedback(trigger: isAligned) { _, now in now ? .success : nil }
        .onAppear { compass.start() }
        .onDisappear { compass.stop() }
    }

    private var guidance: Text {
        guard compass.hasCompass else { return Text("qibla.noCompass") }
        guard let turn else { return Text("qibla.locating") }
        if isAligned { return Text("qibla.aligned") }
        return Text(turn > 0 ? "qibla.turnRight" : "qibla.turnLeft")
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppColors.mutedText)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("common.close"))
            Spacer()
        }
        .overlay {
            Text("qibla.title")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var deniedNote: some View {
        VStack(spacing: 12) {
            Text("qibla.locationDenied")
                .font(.body)
                .foregroundStyle(AppColors.mutedText)
            Button("reminder.openSettings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .font(.headline)
            .foregroundStyle(AppColors.accent)
        }
        .padding(.horizontal, 24)
    }
}
