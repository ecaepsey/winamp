//
//  ContentView.swift
//  Winamp
//
//  Created by Damir Aushenov on 1/3/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        PlayerView()
    }
}

#Preview {
    ContentView()
        .environment(PlayerViewModel())
}
