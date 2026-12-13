//
//  FardTabBar.swift
//  FARD
//

import SwiftUI

/// The bottom tab bar from the Figma design: a small dot above each label.
///
/// We draw our own bar instead of using SwiftUI's TabView, because the system
/// tab bar needs icons and has its own look, which would not match the design.
struct FardTabBar: View {
    /// The selected tab is owned by the parent view; the bar only changes it.
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 4)
        // The background also fills the area under the home indicator.
        .background(AppColors.tabBar.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            // Thin line that separates the bar from the screen content.
            Rectangle()
                .fill(AppColors.border)
                .frame(height: 1)
        }
    }

    private func tabButton(for tab: AppTab) -> some View {
        let isSelected = tab == selectedTab

        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .frame(width: 6, height: 6)
                    // The dot is decoration only, VoiceOver should skip it.
                    .accessibilityHidden(true)
                Text(tab.title)
                    .font(.caption2)
            }
            .foregroundStyle(isSelected ? AppColors.accent : AppColors.mutedText)
            // 44 points is Apple's minimum comfortable touch size.
            .frame(maxWidth: .infinity, minHeight: 44)
            // Makes the whole area tappable, not only the text.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // VoiceOver reads "selected" for the current tab.
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var selectedTab = AppTab.today

    VStack {
        Spacer()
        FardTabBar(selectedTab: $selectedTab)
    }
    .background(AppColors.background)
    .environment(\.layoutDirection, .rightToLeft)
}
