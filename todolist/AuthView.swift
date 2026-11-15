//
//  AuthView.swift
//  todolist
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    
    @State private var isSignUp: Bool = false
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                // Simple Header
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("To-Do List")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(isSignUp ? "Create a Firebase account to continue" : "Sign in with Firebase to continue")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // Simple Log In / Sign Up Switcher
                Picker("Mode", selection: $isSignUp) {
                    Text("Log In").tag(false)
                    Text("Sign Up").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: isSignUp) { _ in
                    authManager.errorMessage = nil
                }
                
                // Simple Input Fields
                VStack(spacing: 14) {
                    if isSignUp {
                        TextField("Full Name", text: $name)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                            .submitLabel(.next)
                    }
                    
                    TextField("Email", text: $email)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .submitLabel(.next)
                    
                    SecureField("Password (min 6 characters)", text: $password)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .submitLabel(.go)
                        .onSubmit {
                            submit()
                        }
                }
                .padding(.horizontal)
                
                // Error message
                if let error = authManager.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Submit Button
                Button(action: submit) {
                    HStack {
                        if authManager.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text(isSignUp ? "Sign Up" : "Log In")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                .disabled(authManager.isLoading)
                .padding(.horizontal)
                
                // Toggle mode prompt
                Button(action: {
                    isSignUp.toggle()
                    authManager.errorMessage = nil
                }) {
                    Text(isSignUp ? "Already have an account? Log In" : "Don't have an account? Sign Up")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                
                Spacer()
            }
            .padding()
        }
    }
    
    private func submit() {
        Task {
            if isSignUp {
                _ = await authManager.signUp(name: name, email: email, password: password)
            } else {
                _ = await authManager.signIn(email: email, password: password)
            }
        }
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        AuthView()
            .environmentObject(AuthManager())
    }
}
