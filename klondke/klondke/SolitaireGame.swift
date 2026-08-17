//
//  SolitaireGame.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//


import Foundation
import SwiftUI
import Combine

final class SolitaireGame: ObservableObject {


    @Published var tableau: [[Card]] = Array(repeating: [], count: 7)
    @Published var foundations: [[Card]] = Array(repeating: [], count: 4)
    @Published var stock: [Card] = []
    @Published var waste: [Card] = []

    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var gameWon: Bool = false

    private var undoStack: [GameState] = []

    init() {
        newGame()
    }

    // MARK: - New Game

    func newGame() {
        tableau = Array(repeating: [], count: 7)
        foundations = Array(repeating: [], count: 4)
        stock = []
        waste = []
        score = 0
        moves = 0
        gameWon = false
        undoStack.removeAll()

        var deck = createDeck()
        deck.shuffle()

        // Deal tableau
        for column in 0..<7 {
            for row in 0...column {
                var card = deck.removeLast()
                card.faceUp = row == column
                tableau[column].append(card)
            }
        }

        // Remaining cards go to stock
        stock = deck
    }

    private func createDeck() -> [Card] {
        var deck: [Card] = []

        for suit in Suit.allCases {
            for rank in 1...13 {
                deck.append(
                    Card(
                        suit: suit,
                        rank: rank,
                        faceUp: false
                    )
                )
            }
        }

        return deck
    }

    // MARK: - Undo

    private func saveState() {
        let state = GameState(
            tableau: tableau,
            foundations: foundations,
            stock: stock,
            waste: waste,
            score: score,
            moves: moves
        )

        undoStack.append(state)
    }

    func undo() {
        guard let previous = undoStack.popLast() else {
            return
        }

        tableau = previous.tableau
        foundations = previous.foundations
        stock = previous.stock
        waste = previous.waste
        score = previous.score
        moves = previous.moves
        gameWon = false
    }

    var canUndo: Bool {
        !undoStack.isEmpty
    }

    // MARK: - Stock

    func drawFromStock() {
        if stock.isEmpty {
            guard !waste.isEmpty else {
                return
            }

            saveState()

            stock = waste.reversed()
            waste.removeAll()

            for index in stock.indices {
                stock[index].faceUp = false
            }

            moves += 1
            return
        }

        saveState()

        var card = stock.removeLast()
        card.faceUp = true
        waste.append(card)

        moves += 1
    }

    // MARK: - Waste

    var wasteTop: Card? {
        waste.last
    }

    // MARK: - Tableau Selection

    func canMoveCard(
        _ card: Card,
        toColumn destination: Int
    ) -> Bool {

        guard destination >= 0 && destination < 7 else {
            return false
        }

        let destinationColumn = tableau[destination]

        if destinationColumn.isEmpty {
            return card.rank == 13
        }

        guard let destinationCard = destinationColumn.last,
              destinationCard.faceUp else {
            return false
        }

        return destinationCard.rank == card.rank + 1 &&
               destinationCard.colorIsRed != card.colorIsRed
    }

    // MARK: - Move Tableau Stack

    func moveTableauCards(
        from sourceColumn: Int,
        cardIndex: Int,
        to destinationColumn: Int
    ) {

        guard sourceColumn != destinationColumn else {
            return
        }

        guard sourceColumn >= 0,
              sourceColumn < 7,
              destinationColumn >= 0,
              destinationColumn < 7 else {
            return
        }

        guard cardIndex >= 0,
              cardIndex < tableau[sourceColumn].count else {
            return
        }

        let movingCards = Array(
            tableau[sourceColumn][cardIndex...]
        )

        guard let firstCard = movingCards.first else {
            return
        }

        guard firstCard.faceUp else {
            return
        }

        guard canMoveCard(
            firstCard,
            toColumn: destinationColumn
        ) else {
            return
        }

        saveState()

        tableau[sourceColumn].removeLast(
            tableau[sourceColumn].count - cardIndex
        )

        tableau[destinationColumn].append(contentsOf: movingCards)

        flipTopCardIfNeeded(
            column: sourceColumn
        )

        moves += 1

        score += 5

        checkWin()
    }

    // MARK: - Waste to Tableau

    func moveWasteToTableau(
        destinationColumn: Int
    ) {

        guard let card = waste.last else {
            return
        }

        guard canMoveCard(
            card,
            toColumn: destinationColumn
        ) else {
            return
        }

        saveState()

        waste.removeLast()
        tableau[destinationColumn].append(card)

        moves += 1
        score += 5

        checkWin()
    }

    // MARK: - Tableau to Foundation

    func moveTableauToFoundation(
        column: Int
    ) {

        guard column >= 0,
              column < 7,
              let card = tableau[column].last,
              card.faceUp else {
            return
        }

        guard canMoveToFoundation(card) else {
            return
        }

        saveState()

        tableau[column].removeLast()

        let foundationIndex = foundationIndex(
            for: card.suit
        )

        foundations[foundationIndex].append(card)

        flipTopCardIfNeeded(
            column: column
        )

        moves += 1
        score += 10

        checkWin()
    }

    // MARK: - Waste to Foundation

    func moveWasteToFoundation() {

        guard let card = waste.last else {
            return
        }

        guard canMoveToFoundation(card) else {
            return
        }

        saveState()

        waste.removeLast()

        let foundationIndex = foundationIndex(
            for: card.suit
        )

        foundations[foundationIndex].append(card)

        moves += 1
        score += 10

        checkWin()
    }

    // MARK: - Foundation Rules

    private func foundationIndex(
        for suit: Suit
    ) -> Int {
        switch suit {
        case .hearts:
            return 0
        case .diamonds:
            return 1
        case .clubs:
            return 2
        case .spades:
            return 3
        }
    }

    func canMoveToFoundation(
        _ card: Card
    ) -> Bool {

        let index = foundationIndex(
            for: card.suit
        )

        let foundation = foundations[index]

        if foundation.isEmpty {
            return card.rank == 1
        }

        guard let topCard = foundation.last else {
            return false
        }

        return card.rank == topCard.rank + 1
    }

    // MARK: - Flip

    private func flipTopCardIfNeeded(
        column: Int
    ) {

        guard let lastIndex = tableau[column].indices.last else {
            return
        }

        if !tableau[column][lastIndex].faceUp {
            tableau[column][lastIndex].faceUp = true
            score += 5
        }
    }

    // MARK: - Win

    private func checkWin() {

        let totalFoundationCards =
            foundations.reduce(0) {
                $0 + $1.count
            }

        if totalFoundationCards == 52 {
            gameWon = true
        }
    }
}
