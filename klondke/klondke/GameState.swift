//
//  GameState.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//

import Foundation
import Foundation

struct GameState: Codable {
    var tableau: [[Card]]
    var foundations: [[Card]]
    var stock: [Card]
    var waste: [Card]

    var score: Int
    var moves: Int
}
