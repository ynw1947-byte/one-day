import SwiftUI
import SwiftData
import PhotosUI

// Compose an entry with text, up to nine photos, or both.
// PhotosPicker needs no full library access. Publishing copies selected photos into the app sandbox.
struct ComposeView: View {
    let strings: Strings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var draft = DraftSession()
    @State private var saveFailed = false
    @State private var loading = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var previews: [UIImage] = []
    @State private var isSaving = false

    private var canPublish: Bool {
        let hasText = !draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (hasText || !previews.isEmpty) && draft.ready && !loading && pickerItems.count == previews.count && !isSaving
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $draft.text)
                    .appFont(17, .medium)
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
                    DraftCancelButton(strings: strings, draft: $draft)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.publish) {
                        isSaving = true
                        Task { await save() }
                    }
                    .disabled(!canPublish)
                }
            }
            .task(id: pickerItems) {
                loading = true
                await loadPreviews(from: pickerItems)
            }
            .disabled(isSaving || !draft.ready)
            .modifier(DraftAutosave(draft: $draft, strings: strings))
            .interactiveDismissDisabled(isSaving)
            .alert(strings.saveError, isPresented: $saveFailed) {
                Button("OK") {}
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
        guard !Task.isCancelled, items == pickerItems else { return }
        previews = images
        loading = false
        if images.count != items.count { saveFailed = true }
    }

    @MainActor
    private func save() async {
        draft.flush()
        var filenames: [String] = []
        var faces = 0
        do {
            for img in previews {
                guard let name = PhotoStore.save(img) else { throw CocoaError(.fileWriteUnknown) }
                filenames.append(name)
                faces += await FaceCounter.count(in: img)
            }
            let trimmed = draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
            modelContext.insert(Post(text: trimmed, photoFilenames: filenames, faceCount: faces))
            try modelContext.save()
        } catch {
            modelContext.rollback()
            filenames.forEach { PhotoStore.delete(filename: $0) }
            isSaving = false
            saveFailed = true
            return
        }
        try? draft.finish()
        dismiss()
    }
}

// Coalesce typing, but flush synchronously when the sheet closes or the app leaves the foreground.
struct DraftAutosave: ViewModifier {
    @Binding var draft: DraftSession
    let strings: Strings
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onAppear { draft.open() }
            .task(id: draft.text) {
                do { try await Task.sleep(for: .milliseconds(350)) } catch { return }
                draft.flush()
            }
            .onChange(of: phase) { _, next in
                if next != .active { draft.flush() }
            }
            .onDisappear { draft.flush() }
            .alert(strings.draftError, isPresented: $draft.failed) {
                Button("OK") {}
            }
    }
}

struct DraftCancelButton: View {
    let strings: Strings
    @Binding var draft: DraftSession
    @Environment(\.dismiss) private var dismiss
    @State private var confirming = false

    var body: some View {
        Button(strings.cancel) {
            if draft.text == draft.original { dismiss() }
            else { confirming = true }
        }
        .confirmationDialog(strings.discardDraft, isPresented: $confirming) {
            Button(strings.discardDraft, role: .destructive) {
                do {
                    try draft.finish()
                    dismiss()
                } catch { draft.failed = true }
            }
        }
    }
}
