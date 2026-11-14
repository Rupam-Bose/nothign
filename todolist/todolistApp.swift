//
//  todolistApp.swift
//  todolist
//
//  Created by Rupam Bose on 14/11/26.
//

import SwiftUI
import FirebaseCore

@main
struct todolistApp: App {
    @StateObject private var authManager: AuthManager
    @StateObject private var todoManager: TodoManager
    
    init() {
        FirebaseApp.configure()
        _authManager = StateObject(wrappedValue: AuthManager())
        _todoManager = StateObject(wrappedValue: TodoManager())
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(todoManager)
        }
    }
}
