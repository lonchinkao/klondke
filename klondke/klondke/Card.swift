//
//  Card.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//

import Foundation
import Foundation

enum Suit: String, CaseIterable, Codable {
    case hearts
    case diamonds
    case clubs
    case spades

    var symbol: String {
        switch self {
        case .hearts:
            return "♥"
        case .diamonds:
            return "♦"
        case .clubs:
            return "♣"
        case .spades:
            return "♠"
        }
    }

    var isRed: Bool {
        self == .hearts || self == .diamonds
    }
}

struct Card: Identifiable, Equatable, Codable {
    let id: UUID
    let suit: Suit
    let rank: Int

    var faceUp: Bool

    init(
        id: UUID = UUID(),
        suit: Suit,
        rank: Int,
        faceUp: Bool = false
    ) {
        self.id = id
        self.suit = suit
        self.rank = rank
        self.faceUp = faceUp
    }

    var rankName: String {
        switch rank {
        case 1:
            return "A"
        case 11:
            return "J"
        case 12:
            return "Q"
        case 13:
            return "K"
        default:
            return String(rank)
        }
    }

    var colorIsRed: Bool {
        suit.isRed
    }
}
