import SwiftUI
import SwiftData

// 帖子详情：全文 + 大图，可编辑文字、可删除（连照片一起从沙盒删掉）
struct PostDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let post: Post

    @State private var isEditing = false
    @State private var draftText = ""
    @State private var showingDeleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(post.createdAt, format: .dateTime.year().month().day().weekday().hour().minute())
                    .font(AppTheme.font(15, .medium))
                    .foregroundStyle(AppTheme.gray)

                if !post.text.isEmpty {
                    Text(post.text)
                        .font(AppTheme.font(17, .medium))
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
                    Label("\(post.faceCount) 个人出现在照片里", systemImage: "person.2")
                        .font(AppTheme.font(12, .medium))
                        .foregroundStyle(AppTheme.gray)
                }
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("记录")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("编辑") {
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
                    .padding()
                    .navigationTitle("编辑文字")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("完成") {
                                post.text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
                                try? modelContext.save()
                                isEditing = false
                            }
                        }
                    }
            }
        }
        .confirmationDialog("删除这条记录？", isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button("删除", role: .destructive) { deletePost() }
        } message: {
            Text("文字和照片都会从 app 里一起删掉，不能恢复。")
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
