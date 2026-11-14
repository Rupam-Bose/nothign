//
//  TodoManager.swift
//  todolist
//

import SwiftUI
import Combine
import FirebaseCore
import FirebaseFirestore

@MainActor
class TodoManager: ObservableObject {
    @Published var items: [TodoItem] = []
    @Published var isLoading: Bool = false
    
    private var listenerRegistration: ListenerRegistration?
    private var currentUserId: String? = nil
    
    private var db: Firestore {
        Firestore.firestore()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
    
    // Configures the manager for the authenticated user
    // Guarantees one user's list is never shown to another user
    func configure(for userId: String?) {
        guard currentUserId != userId else { return }
        
        // 1. Clean up any existing listener
        listenerRegistration?.remove()
        listenerRegistration = nil
        
        // 2. Immediately clear previous user's items from memory
        items.removeAll()
        currentUserId = userId
        
        guard let userId = userId, !userId.isEmpty else {
            return
        }
        
        guard FirebaseApp.app() != nil else { return }
        
        // 3. Load local cache specific to this user (if any)
        loadLocalCache(for: userId)
        
        // 4. Attach realtime Firestore listener scoped exclusively to this user's subcollection:
        // /users/{userId}/todos
        isLoading = true
        listenerRegistration = db.collection("users")
            .document(userId)
            .collection("todos")
            .order(by: "createdAt", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                guard let documents = snapshot?.documents else {
                    return
                }
                
                self.items = documents.compactMap { doc -> TodoItem? in
                    try? doc.data(as: TodoItem.self)
                }
                
                self.saveLocalCache(for: userId)
            }
    }
    
    func add(title: String, description: String = "", userId: String) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !userId.isEmpty else { return }
        let cleanDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newItem = TodoItem(
            id: UUID().uuidString,
            title: cleanTitle,
            description: cleanDesc,
            isCompleted: false,
            userId: userId,
            createdAt: Date()
        )
        
        // Optimistic local update
        items.append(newItem)
        saveLocalCache(for: userId)
        
        // Persist to user's isolated Firestore subcollection
        do {
            try db.collection("users")
                .document(userId)
                .collection("todos")
                .document(newItem.id)
                .setData(from: newItem)
        } catch {
            print("Error adding todo to Firestore: \(error.localizedDescription)")
        }
    }
    
    func update(item: TodoItem, newTitle: String, newDescription: String, userId: String) {
        let cleanTitle = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !userId.isEmpty else { return }
        let cleanDesc = newDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Optimistic local update
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].title = cleanTitle
            items[index].description = cleanDesc
            saveLocalCache(for: userId)
        }
        
        db.collection("users")
            .document(userId)
            .collection("todos")
            .document(item.id)
            .updateData([
                "title": cleanTitle,
                "description": cleanDesc
            ])
    }
    
    func toggle(item: TodoItem, userId: String) {
        guard !userId.isEmpty else { return }
        let newStatus = !item.isCompleted
        
        // Optimistic local update
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isCompleted = newStatus
            saveLocalCache(for: userId)
        }
        
        db.collection("users")
            .document(userId)
            .collection("todos")
            .document(item.id)
            .updateData([
                "isCompleted": newStatus
            ])
    }
    
    func delete(item: TodoItem, userId: String) {
        guard !userId.isEmpty else { return }
        
        // Optimistic local update
        items.removeAll { $0.id == item.id }
        saveLocalCache(for: userId)
        
        db.collection("users")
            .document(userId)
            .collection("todos")
            .document(item.id)
            .delete()
    }
    
    func delete(at offsets: IndexSet, userId: String) {
        guard !userId.isEmpty else { return }
        
        let itemsToDelete = offsets.map { items[$0] }
        items.remove(atOffsets: offsets)
        saveLocalCache(for: userId)
        
        for item in itemsToDelete {
            db.collection("users")
                .document(userId)
                .collection("todos")
                .document(item.id)
                .delete()
        }
    }
    
    // Per-user local cache
    private func cacheKey(for userId: String) -> String {
        return "todos_cache_\(userId)"
    }
    
    private func loadLocalCache(for userId: String) {
        let key = cacheKey(for: userId)
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([TodoItem].self, from: data) {
            self.items = saved
        }
    }
    
    private func saveLocalCache(for userId: String) {
        let key = cacheKey(for: userId)
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
