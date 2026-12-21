import SwiftUI

private struct AppSuggestion: Identifiable {
    let id = UUID()
    let name: String
    let category: String
    let symbol: String
    let detail: String
    let tint: Color
}

struct ContentView: View {
    @State private var suggestions = ContentView.sampleSuggestions
    @State private var kept = 0
    @State private var review = 0
    @State private var lastDecision: (AppSuggestion, Bool)?

    private static var sampleSuggestions: [AppSuggestion] {
        [
            AppSuggestion(name: "Social apps", category: "Example category", symbol: "bubble.left.and.bubble.right.fill", detail: "Review apps you rarely use", tint: .purple),
            AppSuggestion(name: "Games", category: "Example category", symbol: "gamecontroller.fill", detail: "Keep the games you still play", tint: .orange),
            AppSuggestion(name: "Photo editors", category: "Example category", symbol: "camera.filters", detail: "Check for duplicate editing tools", tint: .pink),
            AppSuggestion(name: "Shopping apps", category: "Example category", symbol: "bag.fill", detail: "Review stores you no longer shop at", tint: .teal)
        ]
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea()
            VStack(spacing: 22) {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles").foregroundStyle(.mint)
                        Text("SwipeClean").font(.system(size: 30, weight: .bold, design: .rounded))
                    }
                    Text("A simpler way to review what you keep")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.6))
                }
                .padding(.top, 12)

                HStack(spacing: 12) {
                    stat(title: "Keep", value: kept, color: .green)
                    stat(title: "Review", value: review, color: .orange)
                }

                Spacer(minLength: 4)

                if let current = suggestions.first {
                    card(for: current)
                        .gesture(DragGesture(minimumDistance: 20).onEnded { value in
                            if value.translation.width < -70 { decide(keep: false) }
                            else if value.translation.width > 70 { decide(keep: true) }
                        })
                        .accessibilityElement(children: .combine)
                        .accessibilityHint("Swipe right to keep or left to mark for review. Buttons are also available.")
                } else {
                    completion
                }

                Spacer(minLength: 4)

                if !suggestions.isEmpty {
                    HStack(spacing: 18) {
                        actionButton(title: "Review", symbol: "arrow.left", color: .orange) { decide(keep: false) }
                        actionButton(title: "Keep", symbol: "arrow.right", color: .green) { decide(keep: true) }
                    }
                }

                if lastDecision != nil {
                    Button("Undo last swipe") { undo() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.75))
                }

                Text("Prototype only: this does not scan or uninstall apps.")
                    .font(.caption2).foregroundStyle(.white.opacity(0.45))
                    .multilineTextAlignment(.center)
            }
            .padding(22)
        }
    }

    private func stat(title: String, value: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(value)").font(.title2.bold().monospacedDigit()).foregroundStyle(color)
            Text(title.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }

    private func card(for item: AppSuggestion) -> some View {
        VStack(spacing: 20) {
            HStack {
                Text(item.category.uppercased()).font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(.white.opacity(0.55))
                Spacer()
                Text("\(suggestions.count) LEFT").font(.caption2.weight(.bold).monospacedDigit()).foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
            Image(systemName: item.symbol).font(.system(size: 62, weight: .medium)).foregroundStyle(item.tint)
                .frame(width: 124, height: 124).background(item.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 34))
            Text(item.name).font(.system(size: 28, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
            Text(item.detail).font(.body).foregroundStyle(.white.opacity(0.62)).multilineTextAlignment(.center)
            Spacer()
            HStack {
                Label("Swipe left", systemImage: "arrow.left").foregroundStyle(.orange)
                Spacer()
                Label("Swipe right", systemImage: "arrow.right").foregroundStyle(.green)
            }.font(.caption.weight(.semibold))
        }
        .padding(24).frame(maxWidth: .infinity).frame(height: 390)
        .background(LinearGradient(colors: [Color.white.opacity(0.11), Color.white.opacity(0.045)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 30))
        .overlay(RoundedRectangle(cornerRadius: 30).stroke(.white.opacity(0.1), lineWidth: 1))
    }

    private var completion: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 58)).foregroundStyle(.mint)
            Text("Review complete").font(.title.bold())
            Text("You kept \(kept) and marked \(review) for review.").foregroundStyle(.white.opacity(0.65))
            Button("Start again") {
                suggestions = Self.sampleSuggestions
                kept = 0
                review = 0
                lastDecision = nil
            }.buttonStyle(.borderedProminent).tint(.mint)
        }
        .frame(maxWidth: .infinity).frame(height: 390)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 30))
    }

    private func actionButton(title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(color.opacity(0.16), in: Capsule())
                .overlay(Capsule().stroke(color.opacity(0.55), lineWidth: 1)).foregroundStyle(color)
        }.buttonStyle(.plain)
    }

    private func decide(keep: Bool) {
        guard !suggestions.isEmpty else { return }
        let item = suggestions.removeFirst()
        lastDecision = (item, keep)
        if keep { kept += 1 } else { review += 1 }
    }

    private func undo() {
        guard let decision = lastDecision else { return }
        suggestions.insert(decision.0, at: 0)
        if decision.1 { kept = max(0, kept - 1) } else { review = max(0, review - 1) }
        lastDecision = nil
    }
}
