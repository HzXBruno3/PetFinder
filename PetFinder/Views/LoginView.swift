//
//  LoginView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import SwiftUI

struct LoginView: View {

    @EnvironmentObject private var authVM: AuthViewModel
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showSignUp: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack {
                Spacer()

                VStack(spacing: 24) {
                    
                    Text("Login")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)

                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .textContentType(.emailAddress)
                            .autocorrectionDisabled(true)
                            .keyboardType(.emailAddress)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(10)

                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }

                    if let error = errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    if let error = authVM.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }

                    Button(action: login) {
                        Text("Login")
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }

                    HStack {
                        Text("Ainda não tem conta?")
                        Button {
                            showSignUp = true
                        } label: {
                            Text("Criar conta")
                                .fontWeight(.semibold)
                        }
                    }
                    .font(.footnote)

                }
                .padding(.horizontal)
                
                Spacer() // empurra o conteúdo para o centro vertical
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
            // Navegação para Sign Up
        }
    }

    func login() {
        if email.isEmpty || password.isEmpty {
            errorMessage = "Todos os campos são obrigatórios"
            return
        }

        errorMessage = nil
        Task { await authVM.signIn(email: email, password: password) }
    }
}


#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
