//
//  ModelRuntime.swift
//  ProofDeck
//
//  Runtime probe for the AI backing layer. ModelLayerSelector stays pure and
//  testable; this file is the only place that asks the OS and the Foundation
//  Models framework what is actually available on the running device.
//
//  Everything here degrades quietly: when the framework is missing (older SDK),
//  when the OS is below 26.0, or when the on-device model is not ready, the
//  selector falls back to the L1 rule engine.
//

import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

enum ModelRuntime {

    /// Current availability, sampled once per call. Cheap enough to call from
    /// a view body; the underlying checks are cached by the system.
    static var availability: ModelAvailability {
        let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        var intelligenceSupport = false
        var modelReady = false

        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            #if canImport(FoundationModels)
            intelligenceSupport = true
            if case .available = SystemLanguageModel.default.availability {
                modelReady = true
            }
            #endif
        }

        return ModelAvailability(
            iosMajorVersion: major,
            deviceSupportsAppleIntelligence: intelligenceSupport,
            onDeviceModelAvailable: modelReady
        )
    }

    /// True when the on-device model can serve this request right now.
    static var canUseOnDeviceModel: Bool {
        ModelLayerSelector.layer(for: availability) == .onDeviceModel
    }
}
