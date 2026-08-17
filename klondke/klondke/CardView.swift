//
//  CardView.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//

import Foundation
import SwiftUI

struct CardView: View {

    let card: Card

    var body: some View {
        ZStack {

            RoundedRectangle(
                cornerRadius: 7
            )
            .fill(
                card.faceUp
                ? Color.white
                : Color.blue
            )

            RoundedRectangle(
                cornerRadius: 7
            )
            .stroke(
                Color.black.opacity(0.35),
                lineWidth: 1
            )

            if card.faceUp {

                VStack(spacing: 0) {

                    HStack {
                        VStack(spacing: -2) {
                            Text(card.rankName)
                                .font(
                                    .system(
                                        size: 18,
                                        weight: .bold
                                    )
                                )

                            Text(card.suit.symbol)
                                .font(.system(size: 16))
                        }

                        Spacer()
                    }

                    Spacer()

                    Text(card.suit.symbol)
                        .font(.system(size: 30))

                    Spacer()

                    HStack {
                        Spacer()

                        VStack(spacing: -2) {
                            Text(card.suit.symbol)
                                .font(.system(size: 16))

                            Text(card.rankName)
                                .font(
                                    .system(
                                        size: 18,
                                        weight: .bold
                                    )
                                )
                        }
                        .rotationEffect(.degrees(180))
                    }
                }
                .foregroundStyle(
                    card.colorIsRed
                    ? .red
                    : .black
                )
                .padding(5)

            } else {

                RoundedRectangle(
                    cornerRadius: 5
                )
                .stroke(
                    Color.white.opacity(0.5),
                    lineWidth: 2
                )
                .padding(4)

                Text("♠")
                    .font(.system(size: 28))
                    .foregroundStyle(
                        Color.white.opacity(0.3)
                    )
            }
        }
        .aspectRatio(
            0.70,
            contentMode: .fit
        )
    }
}
