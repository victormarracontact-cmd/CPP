//
//  ContentView.swift
//  CPP
//
//  Created by Viktor Mijatović on 8/28/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        // iOS 15 compatible view
        VStack {
            Text("CPP App")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Cestno Prometni Predpisi")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text("Cestno prometni predpisi aplikacija")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif
