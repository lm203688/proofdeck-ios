//
//  ProofDeckWidgets.swift
//  ProofDeckWidget
//
//  Extension entry point. Home-screen widget is available on every supported OS;
//  the Control Centre control is iOS 18+ only, so it joins the bundle behind an
//  availability check.
//

import SwiftUI
import WidgetKit

@main
struct ProofDeckWidgets: WidgetBundle {
    var body: some Widget {
        ProofDeckWidget()

        if #available(iOS 18.0, *) {
            ProofDeckArchiveControl()
        }
    }
}
