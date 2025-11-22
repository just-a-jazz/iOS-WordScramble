//
//  ContentView.swift
//  WordScramble
//
//  Created by Jazz Siddiqui on 2025-11-21.
//

import SwiftUI

struct ContentView: View {
    @State private var currentWord = ""
    @State private var usedWords = [String]()
    @State private var rootWord = ""
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    TextField("Enter your word", text: $currentWord)
                        .autocapitalization(.none)
                }
                
                Section {
                    ForEach(usedWords, id: \.self) { usedWord in
                        Text(usedWord)
                    }
                }
            }
            .navigationTitle(rootWord)
            .onSubmit(addWord)
        }
    }
    
    func addWord() {
        let text = currentWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count > 0 else { return }
        
        withAnimation {
            usedWords.insert(text, at: 0)
            currentWord = ""
        }
    }
}

#Preview {
    ContentView()
}
