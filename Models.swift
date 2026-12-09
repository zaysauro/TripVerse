//
//  Models.swift
//  TripVerse
//
//  Created by Melissa Ywahashi on 2025/07/22.
//

import Foundation

struct TripPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var dayPlans: [DayPlan] = []
}

struct DayPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var events: [Event] = []
}

struct Event: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var description: String
    var time: Date
}

struct Post: Identifiable, Codable, Equatable {
    var id = UUID()
    var imageData: Data
    var caption: String
}
