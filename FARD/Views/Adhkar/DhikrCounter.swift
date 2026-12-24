//
//  DhikrCounter.swift
//  FARD
//

import SwiftUI

/// The bottom part of a dhikr: how many times in words, the big round
/// count button with its ring, and the previous and next buttons.
struct DhikrCounter: View {
    let dhikr: Dhikr
    let count: Int
    let canGoBack: Bool
    let onCount: () -> Void
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // An empty text keeps the same height when it is read only once.
            Text(dhikr.countNote ?? " ")
                .font(.subheadline)
                .foregroundStyle(AppColors.accent)

            HStack {
                // "backward" and "forward" flip by themselves in right-to-left.
                sideButton("chevron.backward", label: "adhkar.previous", action: onPrevious)
                    .opacity(canGoBack ? 1 : 0)
                    .disabled(!canGoBack)
                Spacer()
                countButton
                Spacer()
                sideButton("chevron.forward", label: "adhkar.next", action: onNext)
            }
            .padding(.horizontal, 32)
        }
    }

    private var countButton: some View {
        Button(action: onCount) {
            ZStack {
                Circle().fill(AppColors.card)
                Circle().stroke(AppColors.border, lineWidth: 5)
                Circle()
                    .trim(from: 0, to: CGFloat(count) / CGFloat(max(dhikr.count, 1)))
                    .stroke(AppColors.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    // Start the ring from the top instead of the side.
                    .rotationEffect(.degrees(-90))
                    .animation(.snappy, value: count)
                VStack(spacing: 0) {
                    Text(count, format: .number)
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(AppColors.primaryText)
                        .contentTransition(.numericText())
                        .animation(.snappy, value: count)
                    Text("adhkar.of \(dhikr.count)")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.mutedText)
                }
            }
            .frame(width: 120, height: 120)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("read.count"))
        .accessibilityValue(Text("adhkar.position \(count) \(dhikr.count)"))
    }

    private func sideButton(_ icon: String, label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 52, height: 52)
                .overlay(Circle().stroke(AppColors.border))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}
