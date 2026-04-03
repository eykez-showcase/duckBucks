import SwiftUI

// MARK: - Scrooge Duck Mascot

struct ScroogeDuckView: View {
    let healthScore: Int       // 0–3
    var size: CGFloat = 100
    @State private var bounce = false
    @State private var eyeWink = false
    @State private var coinSpin = false

    var body: some View {
        ZStack {
            // Shadow
            Ellipse()
                .fill(.black.opacity(0.25))
                .frame(width: size * 0.8, height: size * 0.15)
                .offset(y: size * 0.52)
                .blur(radius: 4)

            // Duck body + expression
            VStack(spacing: -size * 0.05) {
                // Hat (top hat like Scrooge)
                ScroogeHat(size: size)
                    .offset(y: size * 0.08)

                // Head
                ZStack {
                    // Head circle
                    Circle()
                        .fill(duckColor)
                        .frame(width: size * 0.6, height: size * 0.6)

                    // Beak
                    ScroogeBeak(size: size)
                        .offset(x: size * 0.22, y: size * 0.04)

                    // Eyes
                    HStack(spacing: size * 0.12) {
                        DuckEye(size: size, wink: false)
                        DuckEye(size: size, wink: eyeWink && healthScore == 3)
                    }
                    .offset(x: size * 0.04, y: -size * 0.05)

                    // Expression mouth
                    ExpressionMouth(healthScore: healthScore, size: size)
                        .offset(x: size * 0.06, y: size * 0.12)

                    // Monocle (Scrooge detail)
                    Circle()
                        .stroke(AppColors.gold, lineWidth: size * 0.025)
                        .frame(width: size * 0.16)
                        .offset(x: size * 0.14, y: -size * 0.06)
                }

                // Body
                ZStack {
                    Capsule()
                        .fill(duckColor)
                        .frame(width: size * 0.55, height: size * 0.38)

                    // Coat / collar detail
                    ScroogeCoat(size: size)
                }
                .offset(y: -size * 0.04)
            }
            .offset(y: bounce ? -size * 0.04 : 0)
            .animation(
                .easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                value: bounce
            )

            // Coin stack (bottom right)
            CoinStack(count: coinCount, size: size)
                .offset(x: size * 0.48, y: size * 0.28)
                .rotationEffect(.degrees(coinSpin ? 10 : -5))
                .animation(
                    .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                    value: coinSpin
                )
        }
        .frame(width: size, height: size * 1.1)
        .onAppear {
            bounce = true
            coinSpin = true
            // Wink every few seconds when doing well
            if healthScore == 3 {
                startWinking()
            }
        }
    }

    private var duckColor: Color {
        Color(hex: "F5C842")   // Scrooge's classic golden-white duck color
    }

    private var coinCount: Int {
        switch healthScore {
        case 3: return 4
        case 2: return 3
        case 1: return 2
        default: return 0
        }
    }

    private func startWinking() {
        Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            withAnimation { eyeWink = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation { eyeWink = false }
            }
        }
    }
}

// MARK: - Sub-shapes

struct ScroogeHat: View {
    var size: CGFloat
    var body: some View {
        ZStack(alignment: .bottom) {
            // Brim
            Capsule()
                .fill(Color(hex: "1A1A1A"))
                .frame(width: size * 0.55, height: size * 0.07)
            // Top part
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: "1A1A1A"))
                .frame(width: size * 0.35, height: size * 0.25)
                .offset(y: -size * 0.15)
            // Gold band
            Rectangle()
                .fill(AppColors.gold)
                .frame(width: size * 0.35, height: size * 0.045)
                .offset(y: -size * 0.055)
        }
    }
}

struct ScroogeBeak: View {
    var size: CGFloat
    var body: some View {
        Ellipse()
            .fill(Color(hex: "FF8C00"))
            .frame(width: size * 0.18, height: size * 0.1)
            .overlay(
                Rectangle()
                    .fill(Color(hex: "CC6600"))
                    .frame(width: size * 0.18, height: size * 0.01)
                    .offset(y: size * 0.01)
            )
    }
}

struct DuckEye: View {
    var size: CGFloat
    var wink: Bool
    var body: some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: size * 0.13, height: wink ? size * 0.02 : size * 0.13)
            if !wink {
                Circle()
                    .fill(Color(hex: "1A1A1A"))
                    .frame(width: size * 0.07)
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.025)
                    .offset(x: size * 0.025, y: -size * 0.025)
            }
        }
        .animation(.easeInOut(duration: 0.1), value: wink)
    }
}

struct ExpressionMouth: View {
    var healthScore: Int
    var size: CGFloat
    var body: some View {
        Group {
            switch healthScore {
            case 3:
                // Big grin
                Arc(startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
                    .stroke(Color(hex: "1A1A1A"), lineWidth: size * 0.025)
                    .frame(width: size * 0.2, height: size * 0.1)
            case 2:
                // Neutral smirk
                Arc(startAngle: .degrees(10), endAngle: .degrees(170), clockwise: false)
                    .stroke(Color(hex: "1A1A1A"), lineWidth: size * 0.025)
                    .frame(width: size * 0.16, height: size * 0.06)
            case 1:
                // Worried
                Arc(startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
                    .stroke(Color(hex: "1A1A1A"), lineWidth: size * 0.025)
                    .frame(width: size * 0.16, height: size * 0.07)
                    .offset(y: size * 0.04)
            default:
                // Shocked open mouth
                Ellipse()
                    .fill(Color(hex: "FF4444").opacity(0.8))
                    .frame(width: size * 0.14, height: size * 0.1)
                    .overlay(
                        Ellipse()
                            .stroke(Color(hex: "1A1A1A"), lineWidth: size * 0.02)
                    )
                    .offset(y: size * 0.02)
            }
        }
    }
}

struct ScroogeCoat: View {
    var size: CGFloat
    var body: some View {
        VStack(spacing: 0) {
            // Collar
            Triangle()
                .fill(Color(hex: "2C2C54"))
                .frame(width: size * 0.3, height: size * 0.18)
                .offset(y: -size * 0.08)
            // Tie / cravat
            Circle()
                .fill(AppColors.gold)
                .frame(width: size * 0.08)
                .offset(y: -size * 0.12)
        }
    }
}

struct CoinStack: View {
    var count: Int
    var size: CGFloat
    var body: some View {
        VStack(spacing: -size * 0.02) {
            ForEach(0..<count, id: \.self) { i in
                Coin(size: size * 0.12)
                    .offset(x: CGFloat(i) * size * 0.005)
            }
        }
    }
}

struct Coin: View {
    var size: CGFloat
    var body: some View {
        ZStack {
            Circle()
                .fill(AppColors.gold)
                .frame(width: size, height: size * 0.35)
                .clipShape(Ellipse())
            Ellipse()
                .stroke(AppColors.goldDim, lineWidth: size * 0.08)
                .frame(width: size * 0.8, height: size * 0.28)
            Text("$")
                .font(.system(size: size * 0.22, weight: .black))
                .foregroundColor(AppColors.goldDim)
        }
    }
}

// MARK: - Helper shapes

struct Arc: Shape {
    var startAngle: Angle
    var endAngle: Angle
    var clockwise: Bool

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: clockwise
        )
        return p
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        AppColors.background.ignoresSafeArea()
        VStack(spacing: 30) {
            HStack(spacing: 20) {
                ScroogeDuckView(healthScore: 3, size: 90)
                ScroogeDuckView(healthScore: 2, size: 90)
                ScroogeDuckView(healthScore: 1, size: 90)
                ScroogeDuckView(healthScore: 0, size: 90)
            }
        }
    }
}
