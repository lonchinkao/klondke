//
//  PileView.swift
//  klondke
//
//  Created by lonchin kao on 2026/8/16.
//

import Foundation
import SwiftUI

struct PileView: View {

    let symbol: String?
    let color: Color

    var body: some View {

        ZStack {

            RoundedRectangle(
                cornerRadius: 7
            )
            .fill(
                Color.black.opacity(0.08)
            )

            RoundedRectangle(
                cornerRadius: 7
            )
            .stroke(
                color.opacity(0.35),
                lineWidth: 1.5
            )

            if let symbol {
                Text(symbol)
                    .font(.system(size: 25))
                    .foregroundStyle(
                        color.opacity(0.6)
                    )
            }
        }
        .aspectRatio(
            0.70,
            contentMode: .fit
        )
    }
}
