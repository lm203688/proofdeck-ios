//
//  LaunchHooks.swift
//  ProofDeck
//
//  Launch arguments consumed only by simulator screenshot/recording tooling.
//  They are not part of the shipped UI and resolve to nil/false when absent or
//  malformed, so a normal launch is unaffected.
//

import Foundation

/// Tooling-only launch hooks parsed from `ProcessInfo.arguments`.
struct LaunchHooks: Equatable {
    /// Open this card directly in the detail stack, if it exists.
    var openCard: UUID?
    /// Pre-fill the archive search field.
    var search: String?
    /// Present the new-card editor on launch.
    var openNew: Bool

    static func parse(_ arguments: [String]) -> LaunchHooks {
        var hooks = LaunchHooks(openCard: nil, search: nil, openNew: false)
        for arg in arguments {
            if arg.hasPrefix("-openCard=") {
                hooks.openCard = UUID(uuidString: String(arg.dropFirst("-openCard=".count)))
            } else if arg.hasPrefix("-search=") {
                let value = String(arg.dropFirst("-search=".count))
                hooks.search = value.isEmpty ? nil : value
            } else if arg == "-openNew=1" {
                hooks.openNew = true
            }
        }
        return hooks
    }
}
