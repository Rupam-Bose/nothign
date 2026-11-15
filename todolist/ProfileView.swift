//
//  ProfileView.swift
//  todolist
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var todoManager: TodoManager
    
    var onGoToTasks: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                // User Avatar and Info
                VStack(spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text(authManager.user?.name ?? "User")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(authManager.user?.email ?? "user@example.com")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // Simple Task Stats
                HStack(spacing: 40) {
                    VStack {
                        Text("\(todoManager.items.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Total")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack {
                        Text("\(todoManager.items.filter { $0.isCompleted }.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        Text("Completed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Go to To-Do List Button
                Button(action: onGoToTasks) {
                    HStack {
                        Image(systemName: "checklist")
                        Text("Go to To-Do List")
                            .fontWeight(.semibold)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                
                // Log Out Button
                Button(role: .destructive, action: {
                    authManager.signOut()
                    todoManager.configure(for: nil)
                }) {
                    Text("Log Out")
                        .font(.subheadline)
                        .foregroundColor(.red)
                }
                .padding(.top, 8)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Profile")
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(onGoToTasks: {})
            .environmentObject(AuthManager())
            .environmentObject(TodoManager())
    }
}
