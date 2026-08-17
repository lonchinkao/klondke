//
//  ContentView.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//


import SwiftUI

struct ContentView: View {

    @StateObject private var game = SolitaireGame()

    @State private var selectedTableauColumn: Int?
    @State private var selectedCardIndex: Int?

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                Color.green
                    .ignoresSafeArea()

                VStack(spacing: 10) {

                    topBar

                    topPiles

                    tableauArea(
                        width: geometry.size.width
                    )

                    Spacer(minLength: 5)
                }
                .padding(.horizontal, 8)

                if game.gameWon {
                    winOverlay
                }
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Top Bar

    private var topBar: some View {

        HStack {

            VStack(alignment: .leading) {

                Text("Klondike")
                    .font(
                        .system(
                            size: 25,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.white)

                HStack(spacing: 15) {

                    Text("Moves: \(game.moves)")

                    Text("Score: \(game.score)")
                }
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.9))
            }

            Spacer()

            Button {
                game.undo()
                clearSelection()
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        Color.black.opacity(
                            game.canUndo ? 0.25 : 0.1
                        )
                    )
                    .clipShape(Circle())
            }
            .disabled(!game.canUndo)

            Button {
                game.newGame()
                clearSelection()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        Color.black.opacity(0.25)
                    )
                    .clipShape(Circle())
            }
        }
        .padding(.top, 5)
    }

    // MARK: - Top Piles

    private var topPiles: some View {

        HStack(spacing: 8) {

            // Stock
            Button {
                game.drawFromStock()
                clearSelection()
            } label: {

                if game.stock.isEmpty {

                    PileView(
                        symbol: game.waste.isEmpty
                            ? "↻"
                            : "↻",
                        color: .white
                    )

                } else {

                    CardView(
                        card: game.stock.last!
                    )
                }
            }

            // Waste
            Button {
                selectWaste()
            } label: {

                if let card = game.wasteTop {

                    CardView(card: card)
                        .overlay(
                            RoundedRectangle(
                                cornerRadius: 7
                            )
                            .stroke(
                                Color.yellow.opacity(
                                    selectedCardIsWaste
                                    ? 1
                                    : 0
                                ),
                                lineWidth: 4
                            )
                        )

                } else {

                    PileView(
                        symbol: nil,
                        color: .white
                    )
                }
            }

            Spacer()

            // Foundations
            ForEach(
                0..<4,
                id: \.self
            ) { index in

                foundationView(
                    index: index
                )
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var selectedCardIsWaste: Bool {
        selectedTableauColumn == nil &&
        selectedCardIndex == nil
    }

    // MARK: - Foundation

    private func foundationView(
        index: Int
    ) -> some View {

        let foundation = game.foundations[index]

        return Button {

            if let column = selectedTableauColumn {

                game.moveTableauToFoundation(
                    column: column
                )

                clearSelection()

            } else if game.wasteTop != nil {

                game.moveWasteToFoundation()

                clearSelection()
            }

        } label: {

            if let card = foundation.last {

                CardView(card: card)

            } else {

                PileView(
                    symbol: foundationSymbol(index),
                    color: foundationColor(index)
                )
            }
        }
    }

    private func foundationSymbol(
        _ index: Int
    ) -> String {

        switch index {
        case 0:
            return "♥"
        case 1:
            return "♦"
        case 2:
            return "♣"
        default:
            return "♠"
        }
    }

    private func foundationColor(
        _ index: Int
    ) -> Color {

        switch index {
        case 0, 1:
            return .red
        default:
            return .black
        }
    }

    // MARK: - Tableau

    private func tableauArea(
        width: CGFloat
    ) -> some View {

        let cardWidth =
            (width - 16 - 48) / 7

        return HStack(
            alignment: .top,
            spacing: 8
        ) {

            ForEach(
                0..<7,
                id: \.self
            ) { column in

                tableauColumn(
                    column: column,
                    cardWidth: cardWidth
                )
            }
        }
    }

    private func tableauColumn(
        column: Int,
        cardWidth: CGFloat
    ) -> some View {

        let cards = game.tableau[column]

        return ZStack(
            alignment: .top
        ) {

            if cards.isEmpty {

                Button {

                    tryMoveToEmptyColumn(
                        column: column
                    )

                } label: {

                    PileView(
                        symbol: "K",
                        color: .white
                    )
                    .frame(
                        width: cardWidth
                    )
                }
            }

            ForEach(
                Array(cards.enumerated()),
                id: \.element.id
            ) { index, card in

                Button {

                    cardTapped(
                        column: column,
                        index: index
                    )

                } label: {

                    CardView(
                        card: card
                    )
                    .frame(
                        width: cardWidth
                    )
                    .overlay(
                        RoundedRectangle(
                            cornerRadius: 7
                        )
                        .stroke(
                            isSelected(
                                column: column,
                                index: index
                            )
                            ? Color.yellow
                            : Color.clear,
                            lineWidth: 4
                        )
                    )
                }
                .offset(
                    y: CGFloat(index) *
                    (card.faceUp ? 27 : 13)
                )
                .zIndex(
                    Double(index)
                )
            }
        }
        .frame(
            width: cardWidth,
            height: columnHeight(
                cards: cards,
                cardWidth: cardWidth
            ),
            alignment: .top
        )
    }

    private func columnHeight(
        cards: [Card],
        cardWidth: CGFloat
    ) -> CGFloat {

        guard !cards.isEmpty else {
            return cardWidth / 0.70
        }

        var height: CGFloat = 0

        for (index, card) in cards.enumerated() {

            let y =
                CGFloat(index) *
                (card.faceUp ? 27 : 13)

            height = max(
                height,
                y + cardWidth / 0.70
            )
        }

        return height
    }

    // MARK: - Card Tap

    private func cardTapped(
        column: Int,
        index: Int
    ) {

        let card = game.tableau[column][index]

        guard card.faceUp else {
            return
        }

        // Nothing selected
        if selectedTableauColumn == nil {

            selectedTableauColumn = column
            selectedCardIndex = index

            return
        }

        guard let sourceColumn = selectedTableauColumn,
              let sourceIndex = selectedCardIndex else {
            return
        }

        // Tapping same card deselects it
        if sourceColumn == column &&
            sourceIndex == index {

            clearSelection()
            return
        }

        // Try moving selected stack
        game.moveTableauCards(
            from: sourceColumn,
            cardIndex: sourceIndex,
            to: column
        )

        clearSelection()
    }

    // MARK: - Empty Column

    private func tryMoveToEmptyColumn(
        column: Int
    ) {

        guard let sourceColumn = selectedTableauColumn,
              let sourceIndex = selectedCardIndex else {
            return
        }

        game.moveTableauCards(
            from: sourceColumn,
            cardIndex: sourceIndex,
            to: column
        )

        clearSelection()
    }

    // MARK: - Waste

    private func selectWaste() {

        guard game.wasteTop != nil else {
            return
        }

        // If a tableau card is already selected,
        // tapping waste simply clears selection.
        if selectedTableauColumn != nil {
            clearSelection()
            return
        }

        // Waste can be moved to foundation by
        // tapping its foundation.
    }

    // MARK: - Selection

    private func isSelected(
        column: Int,
        index: Int
    ) -> Bool {

        guard let selectedColumn = selectedTableauColumn,
              let selectedIndex = selectedCardIndex else {
            return false
        }

        return column == selectedColumn &&
               index >= selectedIndex
    }

    private func clearSelection() {
        selectedTableauColumn = nil
        selectedCardIndex = nil
    }

    // MARK: - Win

    private var winOverlay: some View {

        ZStack {

            Color.black.opacity(0.45)
                .ignoresSafeArea()

            VStack(spacing: 20) {

                Text("🎉")
                    .font(.system(size: 65))

                Text("You Win!")
                    .font(
                        .system(
                            size: 35,
                            weight: .bold
                        )
                    )

                Text(
                    "Moves: \(game.moves)\nScore: \(game.score)"
                )
                .multilineTextAlignment(.center)
                .font(.system(size: 18))

                Button {

                    game.newGame()
                    clearSelection()

                } label: {

                    Text("New Game")
                        .font(
                            .system(
                                size: 18,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(.white)
                        .padding(
                            .horizontal,
                            30
                        )
                        .padding(
                            .vertical,
                            14
                        )
                        .background(
                            Color.blue
                        )
                        .clipShape(
                            Capsule()
                        )
                }
            }
            .padding(35)
            .background(
                Color.white
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 25
                )
            )
            .shadow(
                radius: 20
            )
            .padding(30)
        }
    }
}

#Preview {
    ContentView()
}
