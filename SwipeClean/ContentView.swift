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
    @State private var dragOffset: CGSize = .zero

    private static var sampleSuggestions: [AppSuggestion] {
        [
            AppSuggestion(name: "Social apps", category: "Communication", symbol: "bubble.left.and.bubble.right.fill", detail: "Review apps you rarely open", tint: Color(red: 0.55, green: 0.42, blue: 1)),
            AppSuggestion(name: "Games", category: "Entertainment", symbol: "gamecontroller.fill", detail: "Keep the games you still play", tint: Color(red: 1, green: 0.58, blue: 0.28)),
            AppSuggestion(name: "Photo editors", category: "Creativity", symbol: "camera.filters", detail: "Look for tools you no longer need", tint: Color(red: 1, green: 0.38, blue: 0.68)),
            AppSuggestion(name: "Shopping apps", category: "Lifestyle", symbol: "bag.fill", detail: "Review stores you no longer shop at", tint: Color(red: 0.25, green: 0.83, blue: 0.75))
        ]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ambientGlow
            VStack(spacing: 22) {
                header
                stats
                Spacer(minLength: 0)
                if let current = suggestions.first {
                    card(for: current)
                        .offset(x: dragOffset.width, y: dragOffset.height * 0.12)
                        .rotationEffect(.degrees(Double(dragOffset.width / 22)))
                        .gesture(DragGesture()
                            .onChanged { dragOffset = $0.translation }
                            .onEnded { value in
                                if value.translation.width < -90 { withAnimation(.spring(response: 0.32)) { dragOffset = .zero }; decide(keep: false) }
                                else if value.translation.width > 90 { withAnimation(.spring(response: 0.32)) { dragOffset = .zero }; decide(keep: true) }
                                else { withAnimation(.spring(response: 0.35)) { dragOffset = .zero } }
                            })
                        .overlay(alignment: .topLeading) {
                            if dragOffset.width < -25 {
                                swipeStamp("REVIEW", color: .orange).rotationEffect(.degrees(-12)).padding(24).opacity(min(1, abs(dragOffset.width) / 90))
                            }
                        }
                        .overlay(alignment: .topTrailing) {
                            if dragOffset.width > 25 {
                                swipeStamp("KEEP", color: .mint).rotationEffect(.degrees(12)).padding(24).opacity(min(1, abs(dragOffset.width) / 90))
                            }
                        }
                } else {
                    completion
                }
                Spacer(minLength: 0)
                if !suggestions.isEmpty {
                    HStack(spacing: 14) {
                        actionButton(title: "Review", symbol: "arrow.left", color: .orange) { decide(keep: false) }
                        actionButton(title: "Keep", symbol: "arrow.right", color: .mint) { decide(keep: true) }
                    }
                }
                if lastDecision != nil {
                    Button(action: undo) {
                        Label("Undo last swipe", systemImage: "arrow.uturn.backward")
                            .font(.footnote.weight(.semibold)).foregroundStyle(.white.opacity(0.62))
                    }.padding(.top, 1)
                }
                Text("DEMO MODE · No apps are scanned or deleted")
                    .font(.system(size: 10, weight: .medium, design: .rounded)).tracking(1.1)
                    .foregroundStyle(.white.opacity(0.34)).padding(.top, 2)
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 14)
        }
        .preferredColorScheme(.dark)
    }

    private var ambientGlow: some View {
        GeometryReader { proxy in
            Circle().fill(Color.purple.opacity(0.17)).frame(width: 250).blur(radius: 90)
                .position(x: proxy.size.width * 0.08, y: proxy.size.height * 0.24)
            Circle().fill(Color.cyan.opacity(0.12)).frame(width: 230).blur(radius: 90)
                .position(x: proxy.size.width * 0.92, y: proxy.size.height * 0.72)
        }.ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 7) {
            HStack(spacing: 9) {
                Image(systemName: "sparkles").font(.system(size: 19, weight: .semibold)).foregroundStyle(.mint)
                Text("SwipeClean").font(.system(size: 30, weight: .bold, design: .rounded)).tracking(-0.8)
            }
            Text("Make room for what matters.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.52))
        }.frame(maxWidth: .infinity).padding(.bottom, 3)
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat(title: "KEEP", value: kept, symbol: "checkmark.circle.fill", color: .mint)
            stat(title: "REVIEW", value: review, symbol: "eye.fill", color: .orange)
        }
    }

    private func stat(title: String, value: Int, symbol: String, color: Color) -> some View {
        HStack(spacing: 11) {
            Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(value)").font(.system(size: 21, weight: .bold, design: .rounded).monospacedDigit()).foregroundStyle(.white)
                Text(title).font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(.white.opacity(0.43))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 15).padding(.vertical, 13)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous).stroke(.white.opacity(0.10), lineWidth: 1))
    }

    private func card(for item: AppSuggestion) -> some View {
        VStack(spacing: 18) {
            HStack {
                Text(item.category.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.48))
                Spacer()
                Text("\(suggestions.count) LEFT").font(.system(size: 10, weight: .bold, design: .rounded).monospacedDigit()).tracking(1).foregroundStyle(.white.opacity(0.38))
            }
            Spacer(minLength: 8)
            ZStack {
                Circle().fill(item.tint.opacity(0.16)).frame(width: 164, height: 164).blur(radius: 22)
                RoundedRectangle(cornerRadius: 38, style: .continuous)
                    .fill(LinearGradient(colors: [item.tint.opacity(0.24), .white.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 132, height: 132)
                    .overlay(RoundedRectangle(cornerRadius: 38, style: .continuous).stroke(.white.opacity(0.16), lineWidth: 1))
                    .overlay(Image(systemName: item.symbol).font(.system(size: 54, weight: .medium)).foregroundStyle(item.tint))
                    .shadow(color: item.tint.opacity(0.18), radius: 28, y: 8)
            }
            VStack(spacing: 8) {
                Text(item.name).font(.system(size: 27, weight: .bold, design: .rounded)).tracking(-0.5).multilineTextAlignment(.center)
                Text(item.detail).font(.system(size: 14)).foregroundStyle(.white.opacity(0.56)).multilineTextAlignment(.center)
            }
            Spacer(minLength: 8)
            HStack {
                Label("Swipe left", systemImage: "arrow.left").foregroundStyle(.orange)
                Spacer()
                Label("Swipe right", systemImage: "arrow.right").foregroundStyle(.mint)
            }.font(.system(size: 11, weight: .semibold))
        }
        .padding(24).frame(maxWidth: .infinity).frame(height: 390)
        .background {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.085), .white.opacity(0.015)], startPoint: .topLeading, endPoint: .bottomTrailing)))
        }
        .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(LinearGradient(colors: [.white.opacity(0.23), .white.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
        .shadow(color: .black.opacity(0.45), radius: 28, y: 18)
    }

    private func swipeStamp(_ title: String, color: Color) -> some View {
        Text(title).font(.system(size: 17, weight: .black, design: .rounded)).tracking(2)
            .foregroundStyle(color).padding(.horizontal, 13).padding(.vertical, 8)
            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(color.opacity(0.8), lineWidth: 2))
    }

    private var completion: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 58)).foregroundStyle(.mint)
            Text("You're all caught up").font(.system(size: 25, weight: .bold, design: .rounded))
            Text("You kept \(kept) and marked \(review) for review.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.58)).multilineTextAlignment(.center)
            Button {
                suggestions = Self.sampleSuggestions
                kept = 0
                review = 0
                lastDecision = nil
            } label: {
                Label("Start again", systemImage: "arrow.clockwise")
                    .font(.headline).foregroundStyle(.black).padding(.horizontal, 24).padding(.vertical, 14)
                    .background(.mint, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity).frame(height: 390)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(.white.opacity(0.12), lineWidth: 1))
    }

    private func actionButton(title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .frame(maxWidth: .infinity).padding(.vertical, 17)
                .background(color.opacity(0.13), in: Capsule())
                .overlay(Capsule().stroke(color.opacity(0.55), lineWidth: 1))
                .foregroundStyle(color)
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