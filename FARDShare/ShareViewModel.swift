//
//  ShareViewModel.swift
//  FARDShare
//

import Foundation
import Observation
import UIKit

/// The logic behind the share screen: get the text, let the user fix it, save it.
@Observable
final class ShareViewModel {
    enum Phase {
        case loading
        case ready
        case saved
    }

    /// A short line under the text box that explains what happened.
    enum Notice {
        case checkImageText
        case noTextInImage
        case checkXText
        case noTextInXPost
        case xPostFailed
        case linkOnly
        case nothing
        case saveFailed
    }

    private(set) var phase: Phase = .loading
    private(set) var notice: Notice?
    var text = ""
    var isSunnah = false

    /// Only the empty space at the start and end is removed, like in the app.
    var textToSave: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool { phase == .ready && !textToSave.isEmpty }

    /// Reads what the other app shared and fills the text box.
    func load(_ items: [NSExtensionItem]) async {
        switch await SharedContentReader.read(from: items) {
        case .text(let sharedText): text = sharedText
        case .image(let image): await readText(in: image)
        case .xPost(let link): await readText(ofXPost: link)
        case .linkOnly: notice = .linkOnly
        case .nothing: notice = .nothing
        }
        phase = .ready
    }

    private func readText(in image: UIImage) async {
        let lines = (try? await TextRecognitionService.recognizeLines(in: image)) ?? []
        // Lines of one dua usually wrap in a screenshot, so join them.
        text = lines.map(\.text).joined(separator: " ")
        notice = lines.isEmpty ? .noTextInImage : .checkImageText
    }

    private func readText(ofXPost link: URL) async {
        do {
            text = try await XPostReader.text(of: link)
            notice = text.isEmpty ? .noTextInXPost : .checkXText
        } catch {
            notice = .xPostFailed
        }
    }

    /// Puts the text in the inbox. The app adds it to the library when it opens.
    func save() {
        guard canSave else { return }
        do {
            try SharedInbox.add(SharedItem(text: textToSave, isSunnah: isSunnah))
            phase = .saved
        } catch {
            notice = .saveFailed
        }
    }
}
