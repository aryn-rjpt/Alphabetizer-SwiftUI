//
//  Alphabetizer.swift
//  Alphabetizer
//
//  Created by Unthinkable-Mac on 19/05/26.
//

import Foundation

@Observable
class Alphabetizer {
    private let tileCount = 3
    private var vocab: Vocabulary
    private var isAlphabetized = false

    var tiles = [Tile]()
    var score = 0
    var message: Message = .instructions

    init(vocab: Vocabulary = .oceanAnimals) {
        self.vocab = vocab
        startGame()
    }

    /// Checks if tiles are in alphabetical order
    func submit() {

        let userSortedTiles = tiles.sorted {
            $0.position.x < $1.position.x
        }
        
        let alphabeticallySortedTiles = tiles.sorted {
            $0.word.lexicographicallyPrecedes($1.word)
        }
        
        isAlphabetized = userSortedTiles == alphabeticallySortedTiles

        if isAlphabetized {
            score += 1
        }

        message = isAlphabetized ? .youWin : .tryAgain

        for (tile, correctTile) in zip(userSortedTiles, alphabeticallySortedTiles){
            tile.flipped = tile == correctTile
        }
        
        Task { @MainActor in
            try await Task.sleep(for: .seconds(2))
            if isAlphabetized {
                startGame()
            }

            for tile in tiles {
                tile.flipped = false
            }

            message = .instructions

        }

    }

    // MARK: Private Implementation

    /// updates `tiles` with new set of random words
    private func startGame() {
        let words = vocab.selectRandomWords(count: tileCount)
        if tiles.isEmpty {
            for word in words {
                tiles.append(Tile(word: word))
            }
        } else {
            for (tile, word) in zip(tiles, words) {
                tile.word = word
            }
        }

    }
}
