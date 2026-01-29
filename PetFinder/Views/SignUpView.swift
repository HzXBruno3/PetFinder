//
//  SignUpView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import SwiftUI

struct SignUpView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authVM: AuthViewModel

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 24) {
                
                Text("Criar Conta")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()
                    .foregroundStyle(.blue)

                VStack(spacing: 16) {
                    TextField("Nome", text: $name)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)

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

                    SecureField("confirmar Password", text: $confirmPassword)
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

                Button(action: signUp) {
                    Text("Criar conta")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                
                // Link para Login
                HStack {
                    Text("Já tem uma conta?")
                    Button {
                        dismiss()
                    } label: {
                        Text("Login")
                        .fontWeight(.semibold)
                    }
                }
                .font(.footnote)
                .padding(.top, 8)
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    func signUp() {
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }

        errorMessage = nil
        Task {
            await authVM.signUp(name: name, email: email, password: password)
            if authVM.isAuthenticated {
                dismiss()
            }
        }
    }
}


#Preview {
    SignUpView()
        .environmentObject(AuthViewModel())
}
