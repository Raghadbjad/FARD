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
            return RecognizedLine(text: best.string, isUncertain: best.confidence < uncertainBelow)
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
