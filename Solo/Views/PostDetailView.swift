import SwiftUI
import SwiftData

// Show the full text and photos. Users can edit the text or delete the entry and its local photos.
struct PostDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let post: Post
    let strings: Strings

    @State private var isEditing = false
    @State private var draft = DraftSession()
    @State private var saveFailed = false
    @State private var deleteFailed = false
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
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { AppTheme.background.ignoresSafeArea() }
        .navigationTitle(strings.entry)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(strings.edit) {
                    draft = DraftSession(file: TextDraft(postID: post.id), original: post.text)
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
                TextEditor(text: $draft.text)
                    .appFont(17, .medium)
                    .padding()
                    .navigationTitle(strings.editText)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            DraftCancelButton(strings: strings, draft: $draft)
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(strings.done) {
                                post.text = draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
                                do {
                                    try modelContext.save()
                                    try? draft.finish()
                                    isEditing = false
                                } catch {
                                    modelContext.rollback()
                                    saveFailed = true
                                }
                            }
                        }
                    }
            }
            .disabled(!draft.ready)
            .modifier(DraftAutosave(draft: $draft, strings: strings))
            .alert(strings.saveError, isPresented: $saveFailed) { Button("OK") {} }
        }
        .alert(strings.saveError, isPresented: $deleteFailed) { Button("OK") {} }
        .confirmationDialog(strings.deleteTitle, isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button(strings.delete, role: .destructive) { deletePost() }
        } message: {
            Text(strings.deleteMessage)
        }
    }

    private func deletePost() {
        let file = TextDraft(postID: post.id)
        let photos = post.photoFilenames
        modelContext.delete(post)
        do {
            try modelContext.save()
            try? file.clear()
            photos.forEach { PhotoStore.delete(filename: $0) }
            dismiss()
        } catch {
            modelContext.rollback()
            deleteFailed = true
        }
    }
}
