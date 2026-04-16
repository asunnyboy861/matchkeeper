import SwiftUI
import StoreKit

struct SubscriptionView: View {
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTier: SubscriptionTier = .premium
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    
                    currentPlanSection
                    
                    tierSelectionSection
                    
                    featuresComparisonSection
                    
                    restorePurchasesButton
                }
                .padding()
            }
            .navigationTitle("Upgrade to Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Purchase Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
            
            Text("Unlock Premium Features")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Get unlimited matches, advanced statistics, and more")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }
    
    private var currentPlanSection: some View {
        Group {
            if subscriptionManager.currentTier != .free {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Current Plan")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(subscriptionManager.currentTier.displayName)
                            .font(.headline)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.green.opacity(0.1))
                )
            }
        }
    }
    
    private var tierSelectionSection: some View {
        VStack(spacing: 12) {
            Text("Choose Your Plan")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(SubscriptionTier.allCases.filter { $0.isPaid }, id: \.self) { tier in
                SubscriptionTierCard(
                    tier: tier,
                    isSelected: selectedTier == tier,
                    isCurrentPlan: subscriptionManager.currentTier == tier,
                    product: subscriptionManager.products.first { $0.id == tier.rawValue }
                ) {
                    selectedTier = tier
                }
            }
        }
    }
    
    private var featuresComparisonSection: some View {
        VStack(spacing: 16) {
            Text("Feature Comparison")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                FeatureRow(
                    icon: "person.2.fill",
                    title: "Active Matches",
                    freeValue: "Up to 5",
                    premiumValue: "Unlimited"
                )
                
                FeatureRow(
                    icon: "bell.fill",
                    title: "Reminder Levels",
                    freeValue: "2 levels",
                    premiumValue: "4 levels"
                )
                
                FeatureRow(
                    icon: "chart.bar.fill",
                    title: "Statistics Dashboard",
                    freeValue: "No",
                    premiumValue: "Yes"
                )
                
                FeatureRow(
                    icon: "rectangle.on.rectangle",
                    title: "Widget Support",
                    freeValue: "No",
                    premiumValue: "Yes"
                )
                
                FeatureRow(
                    icon: "icloud.fill",
                    title: "iCloud Sync",
                    freeValue: "No",
                    premiumValue: "Yes"
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
        }
    }
    
    private var restorePurchasesButton: some View {
        Button("Restore Purchases") {
            Task {
                await subscriptionManager.restorePurchases()
            }
        }
        .font(.subheadline)
        .foregroundColor(.secondary)
        .padding(.top)
    }
    
    private func purchaseSelectedTier() {
        guard let product = subscriptionManager.products.first(where: { $0.id == selectedTier.rawValue }) else {
            errorMessage = "Product not found"
            showError = true
            return
        }
        
        isPurchasing = true
        
        Task {
            do {
                _ = try await subscriptionManager.purchase(product)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }
}

struct SubscriptionTierCard: View {
    let tier: SubscriptionTier
    let isSelected: Bool
    let isCurrentPlan: Bool
    let product: Product?
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(tier.displayName)
                            .font(.headline)
                        
                        if tier.hasFreeTrial {
                            Text("\(tier.freeTrialDays!)-day free trial")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(4)
                        }
                        
                        if isCurrentPlan {
                            Text("Current")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.1))
                                .foregroundColor(.green)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(tier.price)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                } else {
                    Image(systemName: "circle")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? Color.blue.opacity(0.05) : Color.clear)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let freeValue: String
    let premiumValue: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.subheadline)
            
            Spacer()
            
            HStack(spacing: 16) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Free")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(freeValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Premium")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(premiumValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
            }
        }
    }
}

struct SubscriptionView_Previews: PreviewProvider {
    static var previews: some View {
        SubscriptionView()
    }
}
