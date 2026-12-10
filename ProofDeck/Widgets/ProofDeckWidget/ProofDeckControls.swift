//
//  ProofDeckControls.swift
//  ProofDeckWidget
//
//  Control Centre / lock-screen control (iOS 18+). A control surface cannot host
//  app UI, so the button hands the tap back to the app and lets the existing
//  archive screen pick up where the user left off. No data is read here.
//

import AppIntents
import SwiftUI
import WidgetKit

/// Hand-off intent: the only job is to bring the app forward.
struct ProofDeckOpenArchiveIntent: AppIntent {
    static var title: LocalizedStringResource = "Open ArchiveDeck"
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        return .result()
    }
}

@available(iOS 18.0, *)
struct ProofDeckArchiveControl: ControlWidget {
    static let kind = "com.lixing.proofdeck.control.archive"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: ProofDeckOpenArchiveIntent()) {
                Label("Archive", systemImage: "archivebox")
            }
        }
        .displayName("Open archive")
        .description("Jump straight to the reusable proof cards you already archived.")
    }
}
