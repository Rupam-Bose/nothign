//
//  AuthManager.swift
//  todolist
//

import SwiftUI
import Combine
import FirebaseCore
import FirebaseAuth

@MainActor
class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var user: UserProfile? = nil
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false
    
    private var authStateListenerHandle: AuthStateDidChangeListenerHandle?
    
    private var auth: Auth {
        Auth.auth()
    }
    
    init() {
        setupAuthListener()
    }
    
    deinit {
        if let handle = authStateListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    private func setupAuthListener() {
        guard FirebaseApp.app() != nil else { return }
        authStateListenerHandle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                guard let self = self else { return }
                if let firebaseUser = firebaseUser {
                    let displayName = firebaseUser.displayName ?? (firebaseUser.email?.components(separatedBy: "@").first?.capitalized ?? "User")
                    self.user = UserProfile(
                        uid: firebaseUser.uid,
                        name: displayName,
                        email: firebaseUser.email ?? ""
                    )
                    self.isAuthenticated = true
                } else {
                    self.user = nil
                    self.isAuthenticated = false
                }
            }
        }
    }
    
    func signIn(email: String, password: String) async -> Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedEmail.isEmpty else {
            self.errorMessage = "Please enter an email address."
            return false
        }
        guard !trimmedPassword.isEmpty else {
            self.errorMessage = "Please enter your password."
            return false
        }
        
        self.isLoading = true
        self.errorMessage = nil
        
        do {
            let result = try await auth.signIn(withEmail: trimmedEmail, password: trimmedPassword)
            let displayName = result.user.displayName ?? (trimmedEmail.components(separatedBy: "@").first?.capitalized ?? "User")
            self.user = UserProfile(uid: result.user.uid, name: displayName, email: trimmedEmail)
            self.isAuthenticated = true
            self.isLoading = false
            return true
        } catch {
            self.isLoading = false
            self.errorMessage = formatAuthError(error)
            return false
        }
    }
    
    func signUp(name: String, email: String, password: String) async -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            self.errorMessage = "Please enter your full name."
            return false
        }
        guard !trimmedEmail.isEmpty else {
            self.errorMessage = "Please enter an email address."
            return false
        }
        guard !trimmedPassword.isEmpty else {
            self.errorMessage = "Please enter a password."
            return false
        }
        guard trimmedPassword.count >= 6 else {
            self.errorMessage = "Password must be at least 6 characters."
            return false
        }
        
        self.isLoading = true
        self.errorMessage = nil
        
        do {
            let result = try await auth.createUser(withEmail: trimmedEmail, password: trimmedPassword)
            // Update display name
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = trimmedName
            try? await changeRequest.commitChanges()
            
            self.user = UserProfile(uid: result.user.uid, name: trimmedName, email: trimmedEmail)
            self.isAuthenticated = true
            self.isLoading = false
            return true
        } catch {
            self.isLoading = false
            self.errorMessage = formatAuthError(error)
            return false
        }
    }
    
    func signOut() {
        do {
            try auth.signOut()
            self.user = nil
            self.isAuthenticated = false
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    private func formatAuthError(_ error: Error) -> String {
        let nsError = error as NSError
        switch nsError.code {
        case AuthErrorCode.invalidEmail.rawValue:
            return "Please enter a valid email address."
        case AuthErrorCode.wrongPassword.rawValue:
            return "Incorrect password. Please try again."
        case AuthErrorCode.userNotFound.rawValue:
            return "No account found with this email."
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return "This email is already registered. Please log in."
        case AuthErrorCode.weakPassword.rawValue:
            return "The password is too weak. Please use at least 6 characters."
        case AuthErrorCode.networkError.rawValue:
            return "Network connection error. Please check your internet connection."
        default:
            return error.localizedDescription
        }
    }
}
