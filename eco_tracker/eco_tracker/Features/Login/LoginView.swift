import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var isSignUp = false
    
    var body: some View {
        ZStack {
            // Cream base and adaptive styling
            Color.ecoCream.ignoresSafeArea()
            
            // Decorative background blurs
            VStack {
                HStack {
                    Circle()
                        .fill(Color.ecoPrimaryGreen.opacity(0.18))
                        .frame(width: 250, height: 250)
                        .blur(radius: 45)
                        .offset(x: -80, y: -40)
                    Spacer()
                }
                Spacer()
                HStack {
                    Spacer()
                    Circle()
                        .fill(Color.ecoSkyBlue.opacity(0.18))
                        .frame(width: 300, height: 300)
                        .blur(radius: 50)
                        .offset(x: 80, y: 80)
                }
            }
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer().frame(height: 40)
                    
                    // Logo widget
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.ecoPrimaryGreen)
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.white)
                        }
                        .shadow(color: Color.ecoPrimaryGreen.opacity(0.35), radius: 8, x: 0, y: 4)
                        
                        Text("Eco Tracker")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                        
                        Text("Your daily environmental carbon coach")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 20)
                    
                    // Credential Form
                    VStack(spacing: 16) {
                        if isSignUp {
                            TextField("Name", text: $username)
                                .textInputAutocapitalization(.words)
                                .padding()
                                .background(Color.white.opacity(0.85))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        TextField("Email Address", text: $email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(Color.white.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        
                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 24)
                    
                    // Main button
                    Button(action: {
                        Task {
                            if isSignUp {
                                _ = await AppState.shared.register(username: username, email: email)
                            } else {
                                let name = username.isEmpty ? email.components(separatedBy: "@").first ?? "Alex" : username
                                _ = await AppState.shared.login(email: email, username: name)
                            }
                        }
                    }) {
                        if AppState.shared.isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(isSignUp ? "Create Account" : "Sign In")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, 16)
                    .background(Color.ecoPrimaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: Color.ecoPrimaryGreen.opacity(0.3), radius: 6, x: 0, y: 3)
                    .padding(.horizontal, 24)
                    .buttonStyle(ScaleButtonStyle())
                    
                    // Toggle signup mode
                    Button(action: {
                        withAnimation {
                            isSignUp.toggle()
                        }
                    }) {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Create one")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.ecoPrimaryGreen)
                    }
                    .padding(.vertical, 4)
                    
                    // Divider
                    HStack {
                        VStack { Divider() }
                        Text("or continue with")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                        VStack { Divider() }
                    }
                    .padding(.horizontal, 36)
                    .padding(.vertical, 8)
                    
                    // OAuth Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            Task {
                                _ = await AppState.shared.login(email: "apple.user@ecotracker.com", username: "Apple User")
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 16))
                                Text("Sign in with Apple")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(ScaleButtonStyle())
                        
                        Button(action: {
                            Task {
                                _ = await AppState.shared.login(email: "google.user@ecotracker.com", username: "Google User")
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "g.circle.fill")
                                    .font(.system(size: 16))
                                Text("Sign in with Google")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundStyle(Color.ecoText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.secondary.opacity(0.15), lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 40)
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
