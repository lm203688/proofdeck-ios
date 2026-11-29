//
//  DemoSeed.swift
//  ProofDeck
//
//  First-launch demo data. Seeds a small, clearly editable set of example cards
//  so the app never opens to an empty screen and App Store captures have content.
//  Seeding only runs when the store has no assets, so real records are never
//  duplicated or overwritten. Names, figures and quotes are illustrative only.
//

import Foundation

enum DemoSeed {

    /// Fixed identifiers for the cards that screenshot tooling opens directly
    /// via the `-openCard=<UUID>` launch argument.
    static let renovationCardID = UUID(uuidString: "B1B00001-0000-4000-8000-000000000001")!
    static let solarCardID = UUID(uuidString: "B1B00002-0000-4000-8000-000000000002")!

    /// Populate example cards and clips if the store is empty.
    static func seedIfEmpty(store: StoreProtocol) {
        guard store.assets().isEmpty else { return }

        let now = Date()

        let renovation = Asset(
            id: renovationCardID,
            projectTitle: "Community wetland renovation plan",
            clientName: "Regional development office",
            role: "Project planner",
            industry: "Rural infrastructure",
            skills: ["Planning", "Feasibility", "Stakeholder coordination"],
            deliverables: [
                Deliverable(title: "Renovation feasibility report", kind: .file),
                Deliverable(title: "Site condition survey", kind: .file),
            ],
            outcomes: [
                Outcome(metric: "Design review cycles", value: "2", unit: "rounds"),
                Outcome(metric: "Planning schedule", value: "6", unit: "months"),
            ],
            testimonial: Testimonial(
                quote: "The plan aligned council, design and construction teams around one scope.",
                source: "Project coordinator, public sector",
                shareable: true
            ),
            reusableNotes: "Use the wetland drainage layout and stakeholder schedule as a template for similar rural public works.",
            mediaLinks: [],
            status: .featured,
            createdAt: now.addingTimeInterval(-86_400 * 6),
            updatedAt: now.addingTimeInterval(-86_400)
        )

        let solar = Asset(
            id: solarCardID,
            projectTitle: "Solar pumping feasibility study",
            clientName: "Agricultural cooperative",
            role: "Technical consultant",
            industry: "Renewable energy",
            skills: ["Feasibility", "Energy audit", "Reporting"],
            deliverables: [
                Deliverable(title: "Pumping demand assessment", kind: .file),
            ],
            outcomes: [
                Outcome(metric: "Water demand mapped", value: "12", unit: "irrigation plots"),
                Outcome(metric: "Self-supply estimate", value: "4.2", unit: "kWp"),
            ],
            testimonial: Testimonial(
                quote: "The study gave a clear go/no-go basis for the pumping scheme.",
                source: "Cooperative lead",
                shareable: true
            ),
            reusableNotes: "Reuse the demand-audit checklist and pump sizing table for off-grid energy reviews.",
            mediaLinks: [],
            status: .archived,
            createdAt: now.addingTimeInterval(-86_400 * 12),
            updatedAt: now.addingTimeInterval(-86_400 * 3)
        )

        let wastewater = Asset(
            id: UUID(),
            projectTitle: "Village wastewater treatment pilot",
            clientName: "Municipal environmental bureau",
            role: "Design lead",
            industry: "Environmental engineering",
            skills: ["Wastewater", "Process design", "Pilot testing"],
            deliverables: [
                Deliverable(title: "Pilot process design", kind: .file),
                Deliverable(title: "Monitoring log", kind: .file),
            ],
            outcomes: [
                Outcome(metric: "Pilot batches monitored", value: "8", unit: "weeks"),
                Outcome(metric: "Treatment pathway", value: "biofilm", unit: ""),
            ],
            testimonial: nil,
            reusableNotes: "Keep the pilot sampling schedule and process notes for the full-scale proposal.",
            mediaLinks: [],
            status: .archived,
            createdAt: now.addingTimeInterval(-86_400 * 20),
            updatedAt: now.addingTimeInterval(-86_400 * 5)
        )

        store.addAsset(renovation)
        store.addAsset(solar)
        store.addAsset(wastewater)

        store.addClip(ReuseClip(
            assetID: renovation.id,
            excerpt: "Drainage layout routes runoff through a planted buffer before discharge.",
            section: .method
        ))
        store.addClip(ReuseClip(
            assetID: renovation.id,
            excerpt: "Two review rounds kept the scope stable through approval.",
            section: .result
        ))
        store.addClip(ReuseClip(
            assetID: solar.id,
            excerpt: "Map each plot's irrigation lift before sizing the array.",
            section: .method
        ))
        store.addClip(ReuseClip(
            assetID: wastewater.id,
            excerpt: "Biofilm pilot ran eight consecutive weeks before scaling.",
            section: .result
        ))
    }
}
