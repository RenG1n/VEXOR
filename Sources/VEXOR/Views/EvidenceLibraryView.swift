import SwiftUI
import UniformTypeIdentifiers

struct EvidenceLibraryView: View {
    @ObservedObject var store: EvidenceLibraryStore
    @State private var showingAddForm = false
    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var showingHistory = false
    @State private var backupDocument: EvidenceBackupDocument?
    @State private var backupMessage: String?
    @State private var selectedCandidate: EvidenceCandidate?
    @State private var searchText = ""
    @State private var selectedCategory = "All"

    private let filterCategories = ["All", "General", "Exploit research", "Kernel", "Bootchain", "Code signing", "Bootstrap", "Package manager", "Compatibility"]

    private var filteredCandidates: [EvidenceCandidate] {
        store.candidates.filter { candidate in
            let matchesCategory = selectedCategory == "All" || candidate.category == selectedCategory
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || candidate.targetDescription.localizedCaseInsensitiveContains(query)
                || candidate.notes.localizedCaseInsensitiveContains(query)
                || candidate.sourceURL.absoluteString.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        NavigationView {
            Group {
                if store.candidates.isEmpty {
                    if let warning = store.storageWarning {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.orange)
                            Text("Library data needs recovery")
                                .font(.headline)
                            Text(warning)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                            Text("Import a valid JSON backup to restore the library.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        emptyState
                    }
                } else {
                    List {
                        if let warning = store.storageWarning {
                            Section("Storage warning") {
                                Label(warning, systemImage: "exclamationmark.triangle.fill")
                                    .font(.footnote)
                                    .foregroundStyle(.orange)
                                Text("Editing and deletion are paused. Import a valid JSON backup to restore the library.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Section("Integrity check") {
                            if store.integrityIssues.isEmpty {
                                Label("No data integrity issues found", systemImage: "checkmark.shield.fill")
                                    .font(.footnote)
                                    .foregroundStyle(.green)
                            } else {
                                ForEach(store.integrityIssues) { issue in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Label(issue.severity.title, systemImage: issue.severity == .error ? "exclamationmark.triangle.fill" : "info.circle")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(issue.severity == .error ? .red : .orange)
                                        Text(issue.message)
                                            .font(.footnote)
                                        Text("Affected records: \(issue.affectedCount)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 3)
                                }
                            }
                        }

                        Section {
                            Text("Saved entries are research leads only. Adding a source does not verify its claims or enable any jailbreak capability.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .listRowBackground(Color.white.opacity(0.04))
                        }

                        Section {
                            Picker("Category", selection: $selectedCategory) {
                                ForEach(filterCategories, id: \.self) { category in
                                    Text(category).tag(category)
                                }
                            }
                        }

                        Section("Research leads · \(filteredCandidates.count) / \(store.candidates.count)") {
                            if filteredCandidates.isEmpty {
                                VStack(spacing: 6) {
                                    Label("No matching entries", systemImage: "magnifyingglass")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Try a different search term or category.")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                            } else {
                                ForEach(filteredCandidates) { candidate in
                                    candidateRowButton(candidate)
                                        .listRowBackground(Color.white.opacity(0.04))
                                        .swipeActions {
                                            Button(role: .destructive) {
                                                store.removeCandidate(id: candidate.id)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationTitle("Evidence library")
            .searchable(text: $searchText, prompt: "Search target, notes, or source")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            exportBackup()
                        } label: {
                            Label("Export JSON backup", systemImage: "square.and.arrow.up")
                        }
                        Button {
                            showingImporter = true
                        } label: {
                            Label("Import JSON backup", systemImage: "square.and.arrow.down")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("Backup options")

                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .accessibilityLabel("Change history")

                    Button {
                        showingAddForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(store.storageWarning != nil)
                    .accessibilityLabel("Add research lead")
                }
            }
            .sheet(isPresented: $showingAddForm) {
                AddEvidenceCandidateView(store: store)
            }
            .sheet(isPresented: $showingHistory) {
                EvidenceHistoryView(events: store.history)
            }
            .sheet(item: $selectedCandidate) { candidate in
                EvidenceCandidateDetailView(candidate: candidate, store: store)
            }
            .fileExporter(
                isPresented: $showingExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: "VEXOR-Evidence-Backup"
            ) { result in
                switch result {
                case .success:
                    backupMessage = "Evidence backup exported."
                case let .failure(error):
                    backupMessage = "Export failed: \\(error.localizedDescription)"
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                importBackup(result)
            }
            .alert("Evidence backup", isPresented: Binding(
                get: { backupMessage != nil },
                set: { if !$0 { backupMessage = nil } }
            )) {
                Button("OK", role: .cancel) { backupMessage = nil }
            } message: {
                Text(backupMessage ?? "")
            }
        }
    }

    private func exportBackup() {
        do {
            backupDocument = EvidenceBackupDocument(data: try store.exportBackup())
            showingExporter = true
        } catch {
            backupMessage = "Could not create backup: \\(error.localizedDescription)"
        }
    }

    private func importBackup(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            guard let url = urls.first else { return }
            let didStartAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didStartAccess { url.stopAccessingSecurityScopedResource() }
            }
            let values = try url.resourceValues(forKeys: [.fileSizeKey])
            guard let fileSize = values.fileSize, fileSize <= 2_000_000 else {
                throw EvidenceBackupError.fileTooLarge
            }
            let data = try Data(contentsOf: url)
            try store.importBackup(from: data)
            backupMessage = "Backup imported. Existing entries were preserved; duplicate IDs were skipped."
        } catch {
            backupMessage = "Import failed: \\(error.localizedDescription)"
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("No research leads yet")
                .font(.title3.weight(.semibold))
            Text("Save a source with its exact device model, iOS version, and OS build. Every entry remains unverified until independent review.")
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 30)
            Button {
                showingAddForm = true
            } label: {
                Label("Add research lead", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func candidateRowButton(_ candidate: EvidenceCandidate) -> some View {
        Button {
            selectedCandidate = candidate
        } label: {
            candidateRow(candidate)
        }
        .buttonStyle(.plain)
    }

    private func candidateRow(_ candidate: EvidenceCandidate) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(candidate.targetDescription)
                    .font(.subheadline.weight(.semibold))
                Spacer(minLength: 8)
                Text(candidate.category.uppercased())
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(.purple)
            }
                .fixedSize(horizontal: false, vertical: true)
            Link(destination: candidate.sourceURL) {
                Label(candidate.sourceURL.host ?? "Open source", systemImage: "link")
                    .font(.footnote)
            }
            if !candidate.notes.isEmpty {
                Text(candidate.notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Label(candidate.validationLabel, systemImage: "clock.badge.questionmark")
                .font(.caption.weight(.medium))
                .foregroundStyle(.orange)
            Text("Review checklist: \(candidate.reviewChecklist.completedCount)/\(candidate.reviewChecklist.totalCount)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("Added \(candidate.addedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 7)
    }
}

private struct AddEvidenceCandidateView: View {
    @ObservedObject var store: EvidenceLibraryStore
    @Environment(\.dismiss) private var dismiss

    @State private var machine = ""
    @State private var version = ""
    @State private var build = ""
    @State private var source = ""
    @State private var notes = ""
    @State private var category = "General"
    @State private var errorMessage: String?

    private let categories = ["General", "Exploit research", "Kernel", "Bootchain", "Code signing", "Bootstrap", "Package manager", "Compatibility"]

    var body: some View {
        NavigationView {
            Form {
                Section("Exact target") {
                    TextField("Hardware identifier (e.g. iPhone14,7)", text: $machine)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("iOS version", text: $version)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Darwin OS build", text: $build)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Classification") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }
                }

                Section("Source") {
                    TextField("HTTPS source URL", text: $source)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Research notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Label("This entry is saved as unverified. It cannot enable exploit compatibility.", systemImage: "lock.shield")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("New research lead")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(machine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || build.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert("Could not save entry", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Unknown error.")
            }
        }
    }

    private func save() {
        do {
            try store.addCandidate(
                machineIdentifier: machine,
                operatingSystemVersion: version,
                osBuildVersion: build,
                source: source,
                notes: notes,
                category: category
            )
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}


private struct EvidenceCandidateDetailView: View {
    @ObservedObject var store: EvidenceLibraryStore
    @State private var candidate: EvidenceCandidate
    @State private var showingEditor = false
    @Environment(\.dismiss) private var dismiss

    init(candidate: EvidenceCandidate, store: EvidenceLibraryStore) {
        self.store = store
        _candidate = State(initialValue: candidate)
    }

    var body: some View {
        NavigationView {
            List {
                Section("Research target") {
                    LabeledContent("Hardware", value: candidate.machineIdentifier)
                    LabeledContent("iOS version", value: candidate.operatingSystemVersion)
                    LabeledContent("OS build", value: candidate.osBuildVersion)
                    LabeledContent("Category", value: candidate.category)
                }
                Section("Source") {
                    Link(destination: candidate.sourceURL) {
                        Label(candidate.sourceURL.absoluteString, systemImage: "link")
                    }
                    .font(.footnote)
                    Text(candidate.notes.isEmpty ? "No notes added." : candidate.notes)
                        .font(.body)
                        .foregroundStyle(candidate.notes.isEmpty ? .secondary : .primary)
                }
                Section("Review checklist · \(candidate.reviewChecklist.completedCount)/\(candidate.reviewChecklist.totalCount)") {
                    ForEach(EvidenceReviewCriterion.allCases) { criterion in
                        Button {
                            let updatedChecklist = candidate.reviewChecklist.toggling(criterion)
                            store.updateReviewChecklist(id: candidate.id, checklist: updatedChecklist)
                            if let updated = store.candidate(id: candidate.id) {
                                candidate = updated
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: candidate.reviewChecklist.isComplete(criterion) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(candidate.reviewChecklist.isComplete(criterion) ? .green : .gray)
                                Text(criterion.title)
                                    .foregroundStyle(.primary)
                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(store.storageWarning != nil)
                    }
                    ProgressView(value: Double(candidate.reviewChecklist.completedCount), total: Double(candidate.reviewChecklist.totalCount))
                    Text("This checklist records maintainer-reported review work only. Even a complete checklist does not independently verify the source or enable jailbreak compatibility.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Validation") {
                    Label(candidate.validationLabel, systemImage: "clock.badge.questionmark")
                        .foregroundStyle(.orange)
                    LabeledContent("Added", value: candidate.addedAt.formatted(date: .long, time: .shortened))
                    LabeledContent("Updated", value: candidate.updatedAt.formatted(date: .long, time: .shortened))
                    Text("This is a user-saved research lead. Its source and claims have not been independently verified and it does not change VEXOR compatibility results.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Research details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Edit") { showingEditor = true }
                        .disabled(store.storageWarning != nil)
                }
            }
            .sheet(isPresented: $showingEditor) {
                EditEvidenceCandidateView(store: store, candidate: candidate) { updated in
                    candidate = updated
                }
            }
        }
    }
}

private struct EditEvidenceCandidateView: View {
    @ObservedObject var store: EvidenceLibraryStore
    let candidate: EvidenceCandidate
    let onSaved: (EvidenceCandidate) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var machine: String
    @State private var version: String
    @State private var build: String
    @State private var source: String
    @State private var notes: String
    @State private var category: String
    @State private var errorMessage: String?

    private let categories = ["General", "Exploit research", "Kernel", "Bootchain", "Code signing", "Bootstrap", "Package manager", "Compatibility"]

    init(store: EvidenceLibraryStore, candidate: EvidenceCandidate, onSaved: @escaping (EvidenceCandidate) -> Void) {
        self.store = store
        self.candidate = candidate
        self.onSaved = onSaved
        _machine = State(initialValue: candidate.machineIdentifier)
        _version = State(initialValue: candidate.operatingSystemVersion)
        _build = State(initialValue: candidate.osBuildVersion)
        _source = State(initialValue: candidate.sourceURL.absoluteString)
        _notes = State(initialValue: candidate.notes)
        _category = State(initialValue: candidate.category)
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Exact target") {
                    TextField("Hardware identifier", text: $machine).textInputAutocapitalization(.never).autocorrectionDisabled()
                    TextField("iOS version", text: $version).textInputAutocapitalization(.never).autocorrectionDisabled()
                    TextField("Darwin OS build", text: $build).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section("Classification") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { item in Text(item).tag(item) }
                    }
                }
                Section("Source") {
                    TextField("HTTPS source URL", text: $source)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    TextField("Research notes (optional)", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                Section {
                    Label("Edits do not verify this lead or enable exploit compatibility.", systemImage: "lock.shield")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Edit research lead")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(machine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || build.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                  || source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert("Could not update entry", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "Unknown error.") }
        }
    }

    private func save() {
        do {
            try store.updateCandidate(
                id: candidate.id,
                machineIdentifier: machine,
                operatingSystemVersion: version,
                osBuildVersion: build,
                source: source,
                notes: notes,
                category: category
            )
            if let updated = store.candidate(id: candidate.id) { onSaved(updated) }
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}


private struct EvidenceHistoryView: View {
    let events: [EvidenceChangeEvent]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Group {
                if events.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)
                        Text("No changes recorded").font(.headline)
                        Text("Creating, editing, deleting, importing, and review-checklist updates will appear here.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(events) { event in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(event.action.title).font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(event.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Text(event.target).font(.footnote)
                            Text(event.detail).font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Change history")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
