//
//  MainTabView.swift
//  todolist
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var todoManager: TodoManager
    @State private var selectedTab: Int = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ProfileView(onGoToTasks: {
                selectedTab = 1
            })
            .tabItem {
                Label("Profile", systemImage: "person.circle")
            }
            .tag(0)
            
            TodoListView()
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }
                .tag(1)
        }
        .task(id: authManager.user?.uid) {
            todoManager.configure(for: authManager.user?.uid)
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(AuthManager())
            .environmentObject(TodoManager())
    }
}
