import SwiftUI
import KTapDomain
import PhotosUI
import UIKit

struct AddPhraseView: View {
    @EnvironmentObject private var viewModel: PhraseViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var englishText = ""
    @State private var koreanText = ""
    @State private var pronunciation = ""
    @State private var selectedImage: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false

    private let defaultIcon = "star.fill"

    private var canSave: Bool {
        !englishText.trimmingCharacters(in: .whitespaces).isEmpty &&
            !koreanText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        iconPreview
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 8)

                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Choose from Library", systemImage: "photo.on.rectangle")
                    }

                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo", systemImage: "camera.fill")
                    }

                    if selectedImage != nil {
                        Button(role: .destructive) {
                            selectedImage = nil
                            photoItem = nil
                        } label: {
                            Label("Use Default Icon", systemImage: "arrow.uturn.backward")
                        }
                    }
                } header: {
                    Text("Icon")
                }

                Section("Phrase") {
                    TextField("English", text: $englishText)
                        .textInputAutocapitalization(.sentences)
                    TextField("Korean", text: $koreanText)
                        .textInputAutocapitalization(.never)
                    TextField("Pronunciation (optional)", text: $pronunciation)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("New Phrase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
            .onChange(of: photoItem) { _, newValue in
                Task { await loadPhoto(newValue) }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker(image: $selectedImage)
                    .ignoresSafeArea()
            }
        }
    }

    @ViewBuilder
    private var iconPreview: some View {
        if let image = selectedImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        } else {
            Image(systemName: defaultIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
                .foregroundStyle(.tint)
                .padding(24)
                .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self),
           let uiImage = UIImage(data: data) {
            await MainActor.run { selectedImage = uiImage }
        }
    }

    private func save() {
        var imagePath: String?
        if let image = selectedImage {
            imagePath = ImageStore.save(image)
        }
        viewModel.addCustomPhrase(
            englishText: englishText.trimmingCharacters(in: .whitespaces),
            koreanText: koreanText.trimmingCharacters(in: .whitespaces),
            pronunciation: pronunciation.trimmingCharacters(in: .whitespaces),
            imageName: defaultIcon,
            imagePath: imagePath
        )
        dismiss()
    }
}
