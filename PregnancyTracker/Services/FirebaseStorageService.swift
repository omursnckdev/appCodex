import Foundation
import FirebaseStorage
import UIKit

class FirebaseStorageService {
    private let storage = Storage.storage()

    enum ImageType: String {
        case profile = "profiles"
        case partner = "partners"
        case prediction = "predictions"
    }

    func uploadImage(_ image: UIImage, type: ImageType, userId: String) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw NSError(domain: "StorageService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to data"])
        }

        let filename = "\(UUID().uuidString).jpg"
        let path = "\(type.rawValue)/\(userId)/\(filename)"
        let storageRef = storage.reference().child(path)

        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        _ = try await storageRef.putDataAsync(imageData, metadata: metadata)
        let downloadURL = try await storageRef.downloadURL()

        return downloadURL.absoluteString
    }

    func deleteImage(at path: String) async throws {
        let storageRef = storage.reference(forURL: path)
        try await storageRef.delete()
    }

    func downloadImage(from url: String) async throws -> UIImage {
        guard let imageURL = URL(string: url) else {
            throw NSError(domain: "StorageService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
        }

        let (data, _) = try await URLSession.shared.data(from: imageURL)

        guard let image = UIImage(data: data) else {
            throw NSError(domain: "StorageService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create image from data"])
        }

        return image
    }
}
