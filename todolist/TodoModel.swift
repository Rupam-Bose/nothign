//
//  TodoModel.swift
//  todolist
//

import Foundation

struct TodoItem: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var title: String
    var description: String = ""
    var isCompleted: Bool = false
    var userId: String = ""
    var createdAt: Date = Date()
}

struct UserProfile: Codable, Equatable {
    var uid: String
    var name: String
    var email: String
}
