import SwiftUI

struct ActionSetupView: View {
    var onDismiss: () -> Void
    let isFromSettings: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        Image(systemName: "bolt.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.blue)
                            .padding(.top, 20)
                        
                        Text("Quick Add Expense")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("Add expenses instantly using your iPhone's hardware buttons without even opening the app.")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        VStack(spacing: 24) {
                            // Action Button Instructions
                            VStack(alignment: .leading, spacing: 12) {
                                Label("For iPhone 15 Pro & Later", systemImage: "iphone.gen3")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Map the Action Button to instantly log an expense:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("1. Open **Settings** > **Action Button**")
                                    Text("2. Swipe to **Shortcut**")
                                    Text("3. Choose **Kharcha Pani** > **Log Expense**")
                                }
                                .font(.subheadline)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(12)
                            }
                            
                            // Back Tap Instructions
                            VStack(alignment: .leading, spacing: 12) {
                                Label("For Older iPhones", systemImage: "hand.tap.fill")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Double-tap the back of your phone to log an expense:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("1. Open **Settings** > **Accessibility**")
                                    Text("2. Tap **Touch** > **Back Tap**")
                                    Text("3. Tap **Double Tap**")
                                    Text("4. Scroll down and choose **Log Expense**")
                                }
                                .font(.subheadline)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        if !isFromSettings {
                            Button(action: {
                                onDismiss()
                            }) {
                                Text("Got it, Let's Go!")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.blue)
                                    .cornerRadius(16)
                            }
                            .padding(.horizontal, 40)
                            .padding(.top, 20)
                            
                            Button("Set Up Later") {
                                onDismiss()
                            }
                            .foregroundColor(.secondary)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isFromSettings {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            onDismiss()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ActionSetupView(onDismiss: {}, isFromSettings: false)
}
