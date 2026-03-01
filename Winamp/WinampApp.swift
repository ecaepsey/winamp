//
//  WinampApp.swift
//  Winamp
//
//  Created by Damir Aushenov on 1/3/26.
//

import SwiftUI

@main
struct WinampApp: App {
    @State private var playerViewModel = PlayerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(playerViewModel)
        }
    }
}
