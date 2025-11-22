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
                        HStack {
                            Image(systemName: "\(usedWord.count).circle")
                            Text(usedWord)
                        }
                    }
                }
            }
            .navigationTitle(rootWord)
            .onAppear(perform: startGame)
            .onSubmit(addWord)
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") { }
            } message: { Text(alertMessage) }
        }
    }
    
    func addWord() {
        let text = currentWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count > 0 else { return }
        
        guard isOriginal(word: text) else {
            wordError(title: "Word has already been used", message: "Try being a little more original 😉")
            return
        }
        
        guard isPossible(word: text) else {
            wordError(title: "Word not possible", message: "\(text) can't be spelled from \(rootWord)")
            return
        }
        
        guard isReal(word: text) else {
            wordError(title: "That's not a real word!", message: "Trying to trick me? 👀")
            return
        }
        
        withAnimation {
            usedWords.insert(text, at: 0)
            currentWord = ""
        }
    }
    
    func startGame() {
        if let fileURL = Bundle.main.url(forResource: "start", withExtension: "txt") {
            if let allWords = try? String(contentsOf: fileURL, encoding: .utf8) {
                let words = allWords.components(separatedBy: "\n")
                self.rootWord = words.randomElement() ?? "silkworm"
                
                return
            }
        }
        
        fatalError( "Couldn't load word list!" )
    }
    
    func isOriginal(word: String) -> Bool { !usedWords.contains(word) }
    
    func isPossible(word: String) -> Bool {
        var tempWord = rootWord
        
        for character in word {
            if let index = tempWord.firstIndex(of: character) {
                tempWord.remove(at: index)
            } else {
                return false
            }
        }
        
        return true
    }
    
    func isReal(word: String) -> Bool {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        
        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: range, startingAt: 0, wrap: false, language: "en")
        
        return misspelledRange.location == NSNotFound
    }
    
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    
    func wordError(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

#Preview {
    ContentView()
}
