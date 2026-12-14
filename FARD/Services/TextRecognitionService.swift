//
//  TextRecognitionService.swift
//  FARD
//

import UIKit
import Vision

/// Reads Arabic text from an image, on the device, with Apple's Vision.
/// Nothing leaves the phone.
enum TextRecognitionService {
    /// Below this confidence (0 to 1) a line is marked as uncertain.
    nonisolated static let uncertainBelow: Float = 0.5

    enum RecognitionError: Error {
        case unreadableImage
    }

    /// Returns the lines found in the image, from top to bottom.
    /// The work runs in the background so the screen does not freeze.
    static func recognizeLines(in image: UIImage) async throws -> [RecognizedLine] {
        guard let cgImage = image.cgImage else { throw RecognitionError.unreadableImage }
        let orientation = CGImagePropertyOrientation(image.imageOrientation)

        return try await Task.detached(priority: .userInitiated) {
            try performRecognition(on: cgImage, orientation: orientation)
        }.value
    }

    nonisolated private static func performRecognition(
        on cgImage: CGImage,
        orientation: CGImagePropertyOrientation
    ) throws -> [RecognizedLine] {
        let request = VNRecognizeTextRequest()
        // .accurate is slower but much better for Arabic.
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["ar-SA"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)
        try handler.perform([request])

        let observations = request.results ?? []

        // Vision measures from the bottom of the image, so a bigger maxY
        // means higher on the page. Sort so the first line is the top one.
        let topToBottom = observations.sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }

        return topToBottom.compactMap { observation in
            guard let best = observation.topCandidates(1).first else { return nil }
            // Skip lines with no Arabic letter: in screenshots these are
            // usually the clock, app names, or noise from dense harakat.
            guard containsArabicLetter(best.string) else { return nil }
            return RecognizedLine(text: best.string, isUncertain: best.confidence < uncertainBelow)
        }
    }

    /// true when the text has at least one letter from the Arabic script.
    nonisolated static func containsArabicLetter(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            switch scalar.value {
            case 0x0621...0x064A,  // Arabic letters
                 0x0671...0x06D3,  // extra Arabic letters (e.g. alef wasla)
                 0xFB50...0xFDFF,  // Arabic presentation forms A
                 0xFE70...0xFEFC:  // Arabic presentation forms B
                return true
            default:
                return false
            }
        }
    }
}

extension CGImagePropertyOrientation {
    /// Photos taken with the camera may be stored sideways. This tells Vision
    /// which way is up, using the orientation UIKit already knows.
    nonisolated init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
