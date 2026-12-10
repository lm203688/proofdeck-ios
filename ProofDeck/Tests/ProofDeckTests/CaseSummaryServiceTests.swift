//
//  CaseSummaryServiceTests.swift
//  ProofDeckTests
//
//  Off-device coverage for the L1/L2 summary service. The model itself cannot
//  run here, so these tests pin the fallback contract and the prompt rules that
//  keep the model from inventing facts.
//

import XCTest
@testable import ProofDeck

final class CaseSummaryServiceTests: XCTestCase {

    private func sampleAsset() -> Asset {
        Asset(
            projectTitle: "Store Redesign",
            role: "Lead Designer",
            industry: "Retail",
            deliverables: [Deliverable(title: "Homepage mockups", kind: .file)],
            outcomes: [Outcome(metric: "Conversion", value: "18", unit: "%")],
            reusableNotes: "Reused the modular card system."
        )
    }

    func testModelNotReadyFallsBackToRuleDraft() async {
        let asset = sampleAsset()
        let availability = ModelAvailability(
            iosMajorVersion: 26,
            deviceSupportsAppleIntelligence: true,
            onDeviceModelAvailable: false
        )

        let result = await CaseSummaryService.draft(for: asset, availability: availability)

        XCTAssertEqual(result.layer, .ruleEngine)
        XCTAssertNil(result.notice)
        XCTAssertEqual(result.text, CaseSummaryDraft.ruleTemplate(for: asset))
    }

    func testOlderSystemNeverUsesModel() async {
        let asset = sampleAsset()
        let availability = ModelAvailability(
            iosMajorVersion: 17,
            deviceSupportsAppleIntelligence: true,
            onDeviceModelAvailable: true
        )

        let result = await CaseSummaryService.draft(for: asset, availability: availability)

        XCTAssertEqual(result.layer, .ruleEngine)
        XCTAssertEqual(result.text, CaseSummaryDraft.ruleTemplate(for: asset))
    }

    func testPromptCarriesOnlyEnteredFactsAndForbidsInvention() {
        let asset = sampleAsset()
        let prompt = OnDeviceCaseSummary.prompt(ruleDraft: "draft", asset: asset)

        XCTAssertTrue(prompt.contains("Conversion: 18%"))
        XCTAssertTrue(prompt.contains("Homepage mockups"))
        XCTAssertTrue(prompt.contains("do not add outcomes"))
        XCTAssertTrue(prompt.contains("keep placeholders in square brackets unchanged"))
    }

    func testPromptOmitsMissingSections() {
        let asset = Asset(projectTitle: "Consulting engagement")
        let prompt = OnDeviceCaseSummary.prompt(ruleDraft: "draft", asset: asset)

        XCTAssertTrue(prompt.contains("Deliverables: —"))
        XCTAssertTrue(prompt.contains("Outcomes: —"))
        XCTAssertFalse(prompt.contains("Client quote"))
    }
}
