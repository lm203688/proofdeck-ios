//
//  AssetListView.swift
//  ProofDeck
//
//  First feature screen: the archived project cards. Search, open a card,
//  create a new one, or share the local CSV snapshot. Empty state when the
//  archive has no matching card yet.
//

import SwiftUI

struct AssetListView: View {

    @EnvironmentObject var viewModel: StoreViewModel
    @State private var path = NavigationPath()
    @State private var showingNew = false
    @State private var draft: ShareDraft?
    @State private var csvURL: URL?

    /// Screenshot tooling opens a card directly (`-openCard=<UUID>`) instead of
    /// driving a tap gesture, so captures never depend on a List selection.
    private static func launchCardID() -> UUID? {
        for arg in ProcessInfo.processInfo.arguments where arg.hasPrefix("-openCard=") {
            return UUID(uuidString: String(arg.dropFirst("-openCard=".count)))
        }
        return nil
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                if viewModel.filteredAssets.isEmpty {
                    ContentUnavailableView(
                        "No archived projects",
                        systemImage: "archivebox",
                        description: Text("Save a completed project as a reusable proof card.")
                    )
                } else {
                    ForEach(viewModel.filteredAssets) { asset in
                        Button {
                            path.append(asset.id)
                        } label: {
                            AssetRow(asset: asset)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search archive")
            .navigationTitle("Archive")
            .navigationDestination(for: UUID.self) { id in
                AssetDetailView(assetID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if let csvURL {
                        ShareLink(item: csvURL, preview: SharePreview("archivedeck-archive.csv")) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNew) {
                AssetEditView(editing: nil)
            }
            .sheet(item: $draft) { draft in
                AssetEditView(editing: nil, draft: draft)
            }
            .onReceive(viewModel.$pendingDraft) { pending in
                guard let pending else { return }
                draft = pending
                viewModel.clearDraft()
            }
            .onAppear(perform: prepareCSV)
            .onAppear {
                if let id = Self.launchCardID(), viewModel.asset(id: id) != nil {
                    path.append(id)
                }
            }
        }
    }

    private func prepareCSV() {
        guard csvURL == nil else { return }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("archivedeck-archive.csv")
        do {
            guard let data = viewModel.csvSnapshot().data(using: .utf8) else { return }
            try data.write(to: url, options: .atomic)
            csvURL = url
        } catch {
            csvURL = nil
        }
    }
}

private struct AssetRow: View {
    let asset: Asset

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(asset.projectTitle)
                    .font(.headline)
                if asset.status == .featured {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }
            }
            let subtitle = [asset.industry, asset.role]
                .compactMap { $0 }
                .joined(separator: " · ")
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if !asset.skills.isEmpty {
                Text(asset.skills.prefix(4).joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
