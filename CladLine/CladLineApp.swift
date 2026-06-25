//
//  CladLineApp.swift
//  CladLine
//

import SwiftUI

@main
struct CladLineApp: App {
    @StateObject private var store = AppStore()
    @StateObject private var theme = ThemeManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(theme)
                .preferredColorScheme(theme.colorScheme)
                .accentColor(CL.primary)
        }
    }
}
