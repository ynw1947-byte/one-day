import SwiftUI
import SwiftData
import PhotosUI

// 发帖：文字 + 最多 9 张照片
// 用 PhotosPicker 选图，不需要相册权限弹窗；发布时照片复制进 app 沙盒
struct ComposeView: View {
    let strings: Strings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var previews: [UIImage] = []
    @State private var isSaving = false

    private var canPublish: Bool {
        let hasText = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (hasText || !previews.isEmpty) && !isSaving
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $text)
                    .font(AppTheme.font(17, .medium))
                    .foregroundStyle(AppTheme.green)
                    .frame(minHeight: 140)
                    .padding(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                    )
                    .padding()

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(previews.enumerated()), id: \.offset) { _, img in
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 90, height: 90)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        PhotosPicker(selection: $pickerItems, maxSelectionCount: 9, matching: .images) {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                                .foregroundStyle(AppTheme.gray)
                                .frame(width: 90, height: 90)
                                .overlay(Image(systemName: "plus").foregroundStyle(AppTheme.gray))
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle(strings.newEntry)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.publish) { Task { await save() } }
                        .disabled(!canPublish)
                }
            }
            .onChange(of: pickerItems) { _, newItems in
                Task { await loadPreviews(from: newItems) }
            }
        }
    }

    private func loadPreviews(from items: [PhotosPickerItem]) async {
        var images: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {
                images.append(img)
            }
        }
        await MainActor.run { previews = images }
    }

    private func save() async {
        isSaving = true
        var filenames: [String] = []
        var faces = 0
        for img in previews {
            if let name = PhotoStore.save(img) {
                filenames.append(name)
                faces += await FaceCounter.count(in: img)
            }
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let post = Post(text: trimmed, photoFilenames: filenames, faceCount: faces)
        await MainActor.run {
            modelContext.insert(post)
            try? modelContext.save()
            dismiss()
        }
    }
}
