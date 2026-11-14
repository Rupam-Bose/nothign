//
//  TodoListView.swift
//  todolist
//

import SwiftUI

struct TodoListView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var todoManager: TodoManager
    
    // Adding new task
    @State private var newTaskTitle: String = ""
    @State private var newTaskDescription: String = ""
    
    // Editing existing task
    @State private var itemToEdit: TodoItem? = nil
    
    private var currentUserId: String {
        authManager.user?.uid ?? ""
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Simple Add Task Box (Title & Description)
                VStack(spacing: 8) {
                    TextField("Task title", text: $newTaskTitle)
                        .padding(10)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(8)
                        .submitLabel(.next)
                    
                    HStack {
                        TextField("Description (optional)", text: $newTaskDescription)
                            .padding(10)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(8)
                            .submitLabel(.done)
                            .onSubmit(addNewTask)
                        
                        Button(action: addNewTask) {
                            Text("Add")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.blue)
                                .cornerRadius(8)
                        }
                        .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 6)
                
                // Tasks List
                if todoManager.items.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "checklist")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text(todoManager.isLoading ? "Loading tasks..." : "No tasks yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(todoManager.items) { item in
                            HStack(alignment: .top, spacing: 12) {
                                // Toggle complete
                                Button(action: {
                                    todoManager.toggle(item: item, userId: currentUserId)
                                }) {
                                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(item.isCompleted ? .green : .gray)
                                        .font(.system(size: 22))
                                }
                                .buttonStyle(.plain)
                                .padding(.top, 2)
                                
                                // Task Title & Description
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.title)
                                        .font(.body)
                                        .fontWeight(.medium)
                                        .strikethrough(item.isCompleted, color: .secondary)
                                        .foregroundColor(item.isCompleted ? .secondary : .primary)
                                    
                                    if !item.description.isEmpty {
                                        Text(item.description)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                // Edit button
                                Button(action: {
                                    itemToEdit = item
                                }) {
                                    Image(systemName: "pencil")
                                        .foregroundColor(.blue)
                                }
                                .buttonStyle(.plain)
                                .padding(.top, 2)
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { offsets in
                            todoManager.delete(at: offsets, userId: currentUserId)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("To-Do List")
            .toolbar {
                EditButton()
            }
            .sheet(item: $itemToEdit) { item in
                EditTaskView(item: item) { newTitle, newDescription in
                    todoManager.update(item: item, newTitle: newTitle, newDescription: newDescription, userId: currentUserId)
                }
            }
            // Isolate tasks to current user
            .task(id: authManager.user?.uid) {
                todoManager.configure(for: authManager.user?.uid)
            }
        }
    }
    
    private func addNewTask() {
        let trimmedTitle = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTitle.isEmpty, !currentUserId.isEmpty {
            todoManager.add(title: trimmedTitle, description: newTaskDescription, userId: currentUserId)
            newTaskTitle = ""
            newTaskDescription = ""
        }
    }
}

// Simple Edit Task Modal
struct EditTaskView: View {
    @Environment(\.dismiss) private var dismiss
    let item: TodoItem
    var onSave: (String, String) -> Void
    
    @State private var title: String = ""
    @State private var description: String = ""
    
    init(item: TodoItem, onSave: @escaping (String, String) -> Void) {
        self.item = item
        self.onSave = onSave
        _title = State(initialValue: item.title)
        _description = State(initialValue: item.description)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Task Title")) {
                    TextField("Title", text: $title)
                }
                
                Section(header: Text("Description (Optional)")) {
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, description)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct TodoListView_Previews: PreviewProvider {
    static var previews: some View {
        TodoListView()
            .environmentObject(AuthManager())
            .environmentObject(TodoManager())
    }
}
