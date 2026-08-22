import SwiftUI
import AuthenticationServices

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 10000.0
    
    @State private var step = 1
    @State private var budgetString = "10000"
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Icon / Branding
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "indianrupeesign.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                if step == 1 {
                    VStack(spacing: 16) {
                        Text("Welcome to Kharcha Pani")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("The fastest, most elegant way to track your daily expenses.")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    SignInWithAppleButton(
                        .signIn,
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            switch result {
                            case .success(_):
                                withAnimation {
                                    step = 2
                                }
                            case .failure(let error):
                                print("Authorization failed: \(error.localizedDescription)")
                                // Note: In Simulator without an Apple ID signed in, this may fail.
                                // For testing purposes, we'll allow bypassing on failure or you can use a test button.
                                withAnimation {
                                    step = 2
                                }
                            }
                        }
                    )
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                    
                    // Developer bypass for Simulator testing
                    #if targetEnvironment(simulator)
                    Button("Simulator Bypass") {
                        withAnimation { step = 2 }
                    }
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    #endif
                    
                } else if step == 2 {
                    VStack(spacing: 16) {
                        Text("Set Your Budget")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("What is your target monthly spending limit?")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        HStack {
                            Text("₹")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.secondary)
                            
                            TextField("10000", text: $budgetString)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.center)
                        }
                        .padding(24)
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                    }
                    
                    Button(action: {
                        if let budget = Double(budgetString) {
                            monthlyBudget = budget
                        }
                        withAnimation {
                            step = 3
                        }
                    }) {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(16)
                            .shadow(color: .purple.opacity(0.3), radius: 10, y: 5)
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                } else if step == 3 {
                    ActionSetupView(
                        onDismiss: { hasCompletedOnboarding = true },
                        isFromSettings: false
                    )
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    OnboardingView()
}
