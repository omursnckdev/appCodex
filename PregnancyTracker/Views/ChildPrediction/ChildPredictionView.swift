import SwiftUI
import PhotosUI

struct ChildPredictionView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @StateObject private var viewModel = ChildPredictionViewModel()

    @State private var showingImagePicker = false
    @State private var imagePickerType: ImagePickerType = .mother

    enum ImagePickerType {
        case mother
        case father
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    if let prediction = viewModel.childPrediction {
                        // Show existing prediction
                        PredictionResultsView(prediction: prediction)
                    } else {
                        // Upload photos
                        UploadPhotosView(
                            viewModel: viewModel,
                            showingImagePicker: $showingImagePicker,
                            imagePickerType: $imagePickerType
                        )
                    }
                }
                .padding(Theme.Spacing.large)
            }
            .background(Theme.Colors.background)
            .navigationTitle("Future Baby")
            .navigationBarTitleDisplayMode(.large)
            .task {
                if let pregnancy = appState.currentPregnancy, let pregnancyId = pregnancy.id {
                    await viewModel.loadPrediction(pregnancyId: pregnancyId)
                }
            }
        }
    }
}

struct UploadPhotosView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    @ObservedObject var viewModel: ChildPredictionViewModel

    @Binding var showingImagePicker: Bool
    @Binding var imagePickerType: ChildPredictionView.ImagePickerType

    @State private var motherImage: UIImage?
    @State private var fatherImage: UIImage?
    @State private var showingMotherPicker = false
    @State private var showingFatherPicker = false
    @State private var selectedMotherItem: PhotosPickerItem?
    @State private var selectedFatherItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            // Header
            VStack(spacing: Theme.Spacing.medium) {
                Image(systemName: "sparkles")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundColor(Theme.Colors.primaryPink)

                Text("Imagine Your Future")
                    .font(Theme.Fonts.title1)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("Upload photos of both parents to generate AI predictions of what your baby might look like at different ages.")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.large)
            }

            // Photo Upload Cards
            VStack(spacing: Theme.Spacing.medium) {
                PhotoUploadCard(
                    title: "Mother's Photo",
                    image: motherImage,
                    photosPickerItem: $selectedMotherItem
                )

                PhotoUploadCard(
                    title: "Father's Photo",
                    image: fatherImage,
                    photosPickerItem: $selectedFatherItem
                )
            }

            // Generate Button
            if motherImage != nil && fatherImage != nil {
                CustomButton(
                    title: viewModel.isLoading ? "Generating..." : "Generate Predictions",
                    action: generatePrediction,
                    isLoading: viewModel.isLoading
                )

                if viewModel.isLoading {
                    VStack(spacing: Theme.Spacing.small) {
                        ProgressView(value: viewModel.uploadProgress)
                            .tint(Theme.Colors.primaryPink)

                        Text(progressMessage)
                            .font(Theme.Fonts.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Theme.Fonts.callout)
                    .foregroundColor(Theme.Colors.error)
                    .padding()
                    .background(Theme.Colors.error.opacity(0.1))
                    .cornerRadius(Theme.CornerRadius.medium)
            }

            // Info Note
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(Theme.Colors.info)
                    Text("Note")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                }

                Text("AI predictions are for entertainment purposes. The actual appearance of your baby will be determined by genetics and may differ from predictions.")
                    .font(Theme.Fonts.callout)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            .padding(Theme.Spacing.medium)
            .background(Theme.Colors.info.opacity(0.1))
            .cornerRadius(Theme.CornerRadius.medium)
        }
        .onChange(of: selectedMotherItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    motherImage = image
                }
            }
        }
        .onChange(of: selectedFatherItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    fatherImage = image
                }
            }
        }
    }

    private var progressMessage: String {
        switch viewModel.uploadProgress {
        case 0..<0.3:
            return "Uploading photos..."
        case 0.3..<0.7:
            return "Analyzing features..."
        case 0.7..<1.0:
            return "Generating predictions..."
        default:
            return "Almost done..."
        }
    }

    private func generatePrediction() {
        guard let userId = authViewModel.currentUserId,
              let pregnancy = appState.currentPregnancy,
              let pregnancyId = pregnancy.id,
              let mother = motherImage,
              let father = fatherImage else {
            return
        }

        Task {
            await viewModel.createPrediction(
                userId: userId,
                pregnancyId: pregnancyId,
                motherImage: mother,
                fatherImage: father
            )
        }
    }
}

struct PhotoUploadCard: View {
    let title: String
    let image: UIImage?
    @Binding var photosPickerItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Text(title)
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.textPrimary)

            PhotosPicker(selection: $photosPickerItem, matching: .images) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 150, height: 150)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Theme.Colors.primaryPink, lineWidth: 3)
                        )
                } else {
                    VStack(spacing: Theme.Spacing.small) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(Theme.Colors.textTertiary)

                        Text("Tap to upload")
                            .font(Theme.Fonts.callout)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .frame(width: 150, height: 150)
                    .background(Theme.Colors.secondaryBackground)
                    .clipShape(Circle())
                }
            }
        }
        .padding(Theme.Spacing.large)
        .frame(maxWidth: .infinity)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}

struct PredictionResultsView: View {
    let prediction: ChildPrediction

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            // Header
            VStack(spacing: Theme.Spacing.small) {
                Text("✨ Your Future Baby ✨")
                    .font(Theme.Fonts.title1)
                    .foregroundColor(Theme.Colors.textPrimary)

                Text("AI-generated predictions")
                    .font(Theme.Fonts.subheadline)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            // Parent Photos
            HStack(spacing: Theme.Spacing.large) {
                ParentPhotoView(title: "Mother", imageURL: prediction.motherImageURL)
                ParentPhotoView(title: "Father", imageURL: prediction.fatherImageURL)
            }

            // Age Predictions
            ForEach(prediction.predictions) { agePrediction in
                AgePredictionCard(prediction: agePrediction)
            }

            // Regenerate Option
            Text("Want to try with different photos?")
                .font(Theme.Fonts.callout)
                .foregroundColor(Theme.Colors.textSecondary)

            // Note: Add a button here to clear current prediction and upload new photos
        }
    }
}

struct ParentPhotoView: View {
    let title: String
    let imageURL: String

    var body: some View {
        VStack(spacing: Theme.Spacing.small) {
            AsyncImage(url: URL(string: imageURL)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Image(systemName: "person.circle.fill")
                        .resizable()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Theme.Colors.primaryPink, lineWidth: 2)
            )

            Text(title)
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textSecondary)
        }
    }
}

struct AgePredictionCard: View {
    let prediction: ChildPrediction.AgePrediction

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Text(prediction.age.displayName)
                .font(Theme.Fonts.title3)
                .foregroundColor(Theme.Colors.textPrimary)

            // Placeholder for generated image
            ZStack {
                LinearGradient(
                    colors: [
                        Theme.Colors.primaryPink.opacity(0.3),
                        Theme.Colors.secondaryLavender.opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: Theme.Spacing.small) {
                    Image(systemName: "photo")
                        .resizable()
                        .frame(width: 60, height: 50)
                        .foregroundColor(Theme.Colors.textTertiary)

                    Text("AI Generated Image")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)

                    Text("(In production, this would show the\nactual AI-generated child image)")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(height: 200)
            .cornerRadius(Theme.CornerRadius.medium)

            Text(prediction.description)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(Theme.Spacing.large)
        .background(Theme.Colors.cardBackground)
        .cornerRadius(Theme.CornerRadius.large)
        .shadow(color: Theme.Shadow.soft, radius: 4, x: 0, y: 2)
    }
}
