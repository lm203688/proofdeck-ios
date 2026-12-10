//
//  CaseSummaryService.swift
//  ProofDeck
//
//  The single entry point that produces a case-summary draft. It always has a
//  draft: the L1 rule template is built first, and the on-device model is only
//  allowed to *rewrite text the user already entered*. No fact recall, no open
//  Q&A, no invented figures — the model gets the rule draft plus the card's own
//  fields as its only source material.
//
//  Every result carries the layer that produced it, so the UI can label
//  AI-generated text and the user can compare against the rule draft.
//

import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

/// Which layer produced a draft.
enum CaseSummaryLayer: String {
    case ruleEngine
    case onDeviceModel
}

/// A finished, always-editable draft plus its provenance.
struct CaseSummaryResult: Equatable {
    var text: String
    var layer: CaseSummaryLayer
    /// Shown next to the draft; nil for the plain rule template.
    var notice: String?
}

enum CaseSummaryService {

    /// Produce a draft for a card. Pass `availability` to exercise the fallback
    /// path off-device; production callers use the default runtime probe.
    static func draft(for asset: Asset,
                      availability: ModelAvailability = ModelRuntime.availability) async -> CaseSummaryResult {
        let ruleDraft = CaseSummaryDraft.ruleTemplate(for: asset)

        guard ModelLayerSelector.layer(for: availability) == .onDeviceModel else {
            return CaseSummaryResult(text: ruleDraft, layer: .ruleEngine, notice: nil)
        }

        guard let refined = await OnDeviceCaseSummary.refine(ruleDraft: ruleDraft, asset: asset),
              !refined.isEmpty else {
            return CaseSummaryResult(
                text: ruleDraft,
                layer: .ruleEngine,
                notice: "On-device model is not ready — showing the rule-based draft."
            )
        }

        return CaseSummaryResult(
            text: refined,
            layer: .onDeviceModel,
            notice: "AI-generated draft — review before you reuse it."
        )
    }
}

/// Thin wrapper around the Foundation Models session. Kept in its own enum so
/// the whole file still compiles on SDKs without the framework.
enum OnDeviceCaseSummary {

    static func refine(ruleDraft: String, asset: Asset) async -> String? {
        guard #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) else { return nil }
        return await refineWithModel(ruleDraft: ruleDraft, asset: asset)
    }

    /// Prompt building is pure and unit-tested; it never adds facts the user did
    /// not enter, and it explicitly forbids inventing numbers.
    static func prompt(ruleDraft: String, asset: Asset) -> String {
        let deliverables = asset.deliverables.map(\.title).joined(separator: ", ")
        let outcomes = asset.outcomes.map { "\($0.metric): \($0.formattedValue)" }.joined(separator: "; ")
        let quote = asset.testimonial?.quote ?? ""

        var lines: [String] = []
        lines.append("Rewrite the case-study draft below as concise professional English.")
        lines.append("Rules: keep every fact, number and name exactly as written; do not add outcomes, clients or claims that are not present; keep the four headings Background, Problem, Approach, Result; keep placeholders in square brackets unchanged; output the draft only.")
        lines.append("")
        lines.append("Draft:")
        lines.append(ruleDraft)
        lines.append("")
        lines.append("Fields on the card (the only allowed source of facts):")
        lines.append("Project: \(asset.projectTitle)")
        lines.append("Role: \(asset.role ?? "—")")
        lines.append("Industry: \(asset.industry ?? "—")")
        lines.append("Deliverables: \(deliverables.isEmpty ? "—" : deliverables)")
        lines.append("Outcomes: \(outcomes.isEmpty ? "—" : outcomes)")
        if !quote.isEmpty {
            lines.append("Client quote: \(quote)")
        }
        return lines.joined(separator: "\n")
    }

    @available(iOS 26.0, macOS 26.0, visionOS 26.0, *)
    private static func refineWithModel(ruleDraft: String, asset: Asset) async -> String? {
        #if canImport(FoundationModels)
        let model = SystemLanguageModel.default
        guard case .available = model.availability else { return nil }

        do {
            let session = LanguageModelSession()
            let response = try await session.respond(to: prompt(ruleDraft: ruleDraft, asset: asset))
            let text = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : text
        } catch {
            return nil
        }
        #else
        return nil
        #endif
    }
}
