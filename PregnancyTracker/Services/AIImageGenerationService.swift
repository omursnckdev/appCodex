import Foundation
import UIKit

class AIImageGenerationService: ObservableObject {
    @Published var isGenerating = false
    @Published var errorMessage: String?
    @Published var generatedImage: UIImage?

    static let shared = AIImageGenerationService()

    // API Configuration
    private let stableDiffusionAPIKey = "YOUR_STABLE_DIFFUSION_API_KEY" // Set this in Configuration
    private let stableDiffusionAPIURL = "https://api.stability.ai/v1/generation/stable-diffusion-xl-1024-v1-0/text-to-image"

    // Alternative: Replicate API
    private let replicateAPIKey = "YOUR_REPLICATE_API_KEY"
    private let replicateAPIURL = "https://api.replicate.com/v1/predictions"

    private init() {}

    // MARK: - Generate Child Prediction Image

    func generateChildPrediction(
        parentImages: [UIImage],
        babyGender: String?,
        additionalPrompt: String? = nil
    ) async -> UIImage? {
        await MainActor.run {
            isGenerating = true
        }

        // Build prompt for image generation
        let prompt = buildChildPredictionPrompt(
            babyGender: babyGender,
            additionalPrompt: additionalPrompt
        )

        // Try Stable Diffusion API first
        if let image = await generateWithStableDiffusion(prompt: prompt) {
            await MainActor.run {
                generatedImage = image
                isGenerating = false
            }
            return image
        }

        // Fallback to local generation or other API
        let fallbackImage = generateLocalPlaceholder(prompt: prompt)

        await MainActor.run {
            generatedImage = fallbackImage
            isGenerating = false
        }

        return fallbackImage
    }

    // MARK: - Stable Diffusion API

    private func generateWithStableDiffusion(prompt: String) async -> UIImage? {
        guard !stableDiffusionAPIKey.isEmpty && stableDiffusionAPIKey != "YOUR_STABLE_DIFFUSION_API_KEY" else {
            return nil
        }

        var request = URLRequest(url: URL(string: stableDiffusionAPIURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(stableDiffusionAPIKey, forHTTPHeaderField: "Authorization")

        let requestBody: [String: Any] = [
            "text_prompts": [
                [
                    "text": prompt,
                    "weight": 1
                ]
            ],
            "cfg_scale": 7,
            "height": 1024,
            "width": 1024,
            "samples": 1,
            "steps": 30
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                await MainActor.run {
                    errorMessage = "Failed to generate image: Invalid response"
                }
                return nil
            }

            // Parse response
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let artifacts = json["artifacts"] as? [[String: Any]],
               let firstArtifact = artifacts.first,
               let base64String = firstArtifact["base64"] as? String,
               let imageData = Data(base64Encoded: base64String),
               let image = UIImage(data: imageData) {
                return image
            }

            return nil
        } catch {
            await MainActor.run {
                errorMessage = "Failed to generate image: \(error.localizedDescription)"
            }
            return nil
        }
    }

    // MARK: - Replicate API (Alternative)

    private func generateWithReplicate(prompt: String) async -> UIImage? {
        guard !replicateAPIKey.isEmpty && replicateAPIKey != "YOUR_REPLICATE_API_KEY" else {
            return nil
        }

        var request = URLRequest(url: URL(string: replicateAPIURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Token \(replicateAPIKey)", forHTTPHeaderField: "Authorization")

        let requestBody: [String: Any] = [
            "version": "stability-ai/sdxl:latest",
            "input": [
                "prompt": prompt,
                "num_outputs": 1,
                "width": 1024,
                "height": 1024
            ]
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 201 else {
                return nil
            }

            // Parse response to get prediction ID
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let predictionUrl = json["urls"] as? [String: String],
                  let getUrl = predictionUrl["get"] else {
                return nil
            }

            // Poll for result
            return try await pollReplicatePrediction(url: getUrl)
        } catch {
            await MainActor.run {
                errorMessage = "Failed to generate image: \(error.localizedDescription)"
            }
            return nil
        }
    }

    private func pollReplicatePrediction(url: String) async throws -> UIImage? {
        var request = URLRequest(url: URL(string: url)!)
        request.setValue("Token \(replicateAPIKey)", forHTTPHeaderField: "Authorization")

        // Poll up to 30 times with 2 second intervals
        for _ in 0..<30 {
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds

            let (data, _) = try await URLSession.shared.data(for: request)

            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? String else {
                continue
            }

            if status == "succeeded" {
                if let output = json["output"] as? [String],
                   let imageUrlString = output.first,
                   let imageUrl = URL(string: imageUrlString),
                   let imageData = try? Data(contentsOf: imageUrl),
                   let image = UIImage(data: imageData) {
                    return image
                }
            } else if status == "failed" {
                return nil
            }
        }

        return nil
    }

    // MARK: - Prompt Building

    private func buildChildPredictionPrompt(
        babyGender: String?,
        additionalPrompt: String?
    ) -> String {
        var prompt = "A beautiful, photorealistic portrait of a young child"

        if let gender = babyGender, gender.lowercased() != "surprise" {
            prompt += ", \(gender.lowercased())"
        }

        prompt += ", adorable face, bright eyes, innocent smile, soft lighting, high quality, professional photography, 8k resolution, detailed features"

        if let additional = additionalPrompt, !additional.isEmpty {
            prompt += ", \(additional)"
        }

        return prompt
    }

    // MARK: - Local Placeholder Generation

    private func generateLocalPlaceholder(prompt: String) -> UIImage {
        // Create a placeholder image with gradient and text
        let size = CGSize(width: 1024, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            // Background gradient
            let colors = [
                UIColor(red: 0.98, green: 0.87, blue: 0.89, alpha: 1.0).cgColor,
                UIColor(red: 1.0, green: 0.92, blue: 0.86, alpha: 1.0).cgColor
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!

            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )

            // Add baby icon
            let babyImage = UIImage(systemName: "figure.child")
            let imageSize: CGFloat = 300
            let imageRect = CGRect(
                x: (size.width - imageSize) / 2,
                y: (size.height - imageSize) / 2 - 50,
                width: imageSize,
                height: imageSize
            )

            babyImage?.withTintColor(.white.withAlphaComponent(0.3)).draw(in: imageRect)

            // Add text
            let text = "Child Prediction"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 48, weight: .bold),
                .foregroundColor: UIColor.white.withAlphaComponent(0.8)
            ]

            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(
                x: (size.width - textSize.width) / 2,
                y: size.height - 150,
                width: textSize.width,
                height: textSize.height
            )

            text.draw(in: textRect, withAttributes: attributes)

            // Add subtitle
            let subtitle = "Configure API keys to generate AI predictions"
            let subtitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 20),
                .foregroundColor: UIColor.white.withAlphaComponent(0.6)
            ]

            let subtitleSize = subtitle.size(withAttributes: subtitleAttributes)
            let subtitleRect = CGRect(
                x: (size.width - subtitleSize.width) / 2,
                y: textRect.maxY + 10,
                width: subtitleSize.width,
                height: subtitleSize.height
            )

            subtitle.draw(in: subtitleRect, withAttributes: subtitleAttributes)
        }
    }

    // MARK: - Face Blending (Advanced Feature)

    func blendParentFaces(_ images: [UIImage]) -> UIImage? {
        // This would use CoreImage or Vision framework to blend parent faces
        // For now, return a placeholder
        guard let firstImage = images.first else { return nil }
        return firstImage
    }
}
