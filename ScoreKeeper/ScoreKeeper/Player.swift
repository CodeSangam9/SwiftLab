//
//  player.swift
//  ScoreKeeper
//
//  Created by KITS on 16/12/26.
//


import Foundation
struct player: Identifiable {
    let id = UUID()
    var name: String
    var score: Int
}
