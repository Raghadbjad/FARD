//
//  ReviewViewModelTests.swift
//  FARDTests
//

import Testing
import UIKit
@testable import FARD

/// Checks the review logic without running Vision.
@MainActor
struct ReviewViewModelTests {

    private let lines = [
        RecognizedLine(text: "first line", isUncertain: false),
        RecognizedLine(text: "second line", isUncertain: true),
    ]

    @Test func linesAreJoinedIntoOneParagraph() {
        #expect(ReviewViewModel.joinedText(of: lines) == "first line second line")
    }

    @Test func onlyUncertainLinesAreUnderlined() {
        let viewModel = ReviewViewModel(image: UIImage())
        viewModel.lines = lines

        let underlined = viewModel.underlinedText.runs
            .filter { $0.underlineStyle != nil }
            .map { String(viewModel.underlinedText[$0.range].characters) }

        #expect(underlined == ["second line"])
        #expect(viewModel.hasUncertainLines)
    }

    @Test func cannotSaveBeforeTextIsReady() {
        let viewModel = ReviewViewModel(image: UIImage())
        viewModel.text = "some text"
        // Still reading: saving must wait for the user to review.
        #expect(!viewModel.canSave)

        viewModel.phase = .ready
        #expect(viewModel.canSave)

        viewModel.text = "   "
        #expect(!viewModel.canSave)
    }
}

/// Checks which recognized lines are kept.
struct ArabicLineFilterTests {

    @Test func keepsArabicLines() {
        #expect(TextRecognitionService.containsArabicLetter("رَبِّ اشْرَحْ لِي صَدْرِي"))
        #expect(TextRecognitionService.containsArabicLetter("9:41 اللهم"))
    }

    @Test func dropsNoiseWithoutArabic() {
        #expect(!TextRecognitionService.containsArabicLetter("O W/I"))
        #expect(!TextRecognitionService.containsArabicLetter("9:41"))
        #expect(!TextRecognitionService.containsArabicLetter(""))
    }
}
