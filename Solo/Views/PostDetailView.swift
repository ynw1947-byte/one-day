import SwiftUI
import SwiftData

// 帖子详情：全文 + 大图，可编辑文字、可删除（连照片一起从沙盒删掉）
struct PostDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let post: Post
    let strings: Strings

    @State private var isEditing = false
    @State private var draftText = ""
    @State private var showingDeleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(post.createdAt, format: .dateTime.year().month().day().weekday().hour().minute())
                    .appFont(15, .medium)
                    .foregroundStyle(AppTheme.gray)

                if !post.text.isEmpty {
                    Text(post.text)
                        .appFont(17, .medium)
                        .foregroundStyle(AppTheme.green)
                }

                ForEach(post.photoFilenames, id: \.self) { filename in
                    if let uiImage = PhotoStore.load(filename: filename) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                if post.faceCount > 0 {
                    Label(strings.facesInPhotos(post.faceCount), systemImage: "person.2")
                        .appFont(12, .medium)
                        .foregroundStyle(AppTheme.gray)
                }
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle(strings.entry)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(strings.edit) {
                    draftText = post.text
                    isEditing = true
                }
                Button(role: .destructive) {
                    showingDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            NavigationStack {
                TextEditor(text: $draftText)
                    .appFont(17, .medium)
                    .padding()
                    .navigationTitle(strings.editText)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(strings.done) {
                                post.text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
                                try? modelContext.save()
                                isEditing = false
                            }
                        }
                    }
            }
        }
        .confirmationDialog(strings.deleteTitle, isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button(strings.delete, role: .destructive) { deletePost() }
        } message: {
            Text(strings.deleteMessage)
        }
    }

    private func deletePost() {
        for filename in post.photoFilenames {
            PhotoStore.delete(filename: filename)
        }
        modelContext.delete(post)
        try? modelContext.save()
        dismiss()
    }
}
