import SwiftUI

struct GoogleLogoView: View {
    var size: CGFloat = 20

    var body: some View {
        Canvas { context, canvasSize in
            let scale = min(canvasSize.width, canvasSize.height) / 24.0

            // Blue
            var blue = Path()
            blue.move(to: CGPoint(x: 23.745 * scale, y: 12.27 * scale))
            blue.addCurve(to: CGPoint(x: 23.555 * scale, y: 10.2 * scale),
                          control1: CGPoint(x: 23.745 * scale, y: 11.57 * scale),
                          control2: CGPoint(x: 23.685 * scale, y: 10.87 * scale))
            blue.addLine(to: CGPoint(x: 12 * scale, y: 10.2 * scale))
            blue.addLine(to: CGPoint(x: 12 * scale, y: 14.71 * scale))
            blue.addLine(to: CGPoint(x: 18.6 * scale, y: 14.71 * scale))
            blue.addCurve(to: CGPoint(x: 16.2 * scale, y: 18.39 * scale),
                          control1: CGPoint(x: 18.31 * scale, y: 16.23 * scale),
                          control2: CGPoint(x: 17.46 * scale, y: 17.53 * scale))
            blue.addLine(to: CGPoint(x: 16.2 * scale, y: 21.44 * scale))
            blue.addLine(to: CGPoint(x: 20.08 * scale, y: 21.44 * scale))
            blue.addCurve(to: CGPoint(x: 23.745 * scale, y: 12.27 * scale),
                          control1: CGPoint(x: 22.35 * scale, y: 19.35 * scale),
                          control2: CGPoint(x: 23.745 * scale, y: 16.27 * scale))
            blue.closeSubpath()
            context.fill(blue, with: .color(Color(hex: 0x4285F4)))

            // Green
            var green = Path()
            green.move(to: CGPoint(x: 12 * scale, y: 24 * scale))
            green.addCurve(to: CGPoint(x: 19.93 * scale, y: 21.09 * scale),
                           control1: CGPoint(x: 15.24 * scale, y: 24 * scale),
                           control2: CGPoint(x: 17.95 * scale, y: 22.92 * scale))
            green.addLine(to: CGPoint(x: 16.05 * scale, y: 18.04 * scale))
            green.addCurve(to: CGPoint(x: 12 * scale, y: 19.2 * scale),
                           control1: CGPoint(x: 14.97 * scale, y: 18.76 * scale),
                           control2: CGPoint(x: 13.6 * scale, y: 19.2 * scale))
            green.addCurve(to: CGPoint(x: 5.28 * scale, y: 14.24 * scale),
                           control1: CGPoint(x: 8.88 * scale, y: 19.2 * scale),
                           control2: CGPoint(x: 6.23 * scale, y: 17.09 * scale))
            green.addLine(to: CGPoint(x: 1.29 * scale, y: 14.24 * scale))
            green.addLine(to: CGPoint(x: 1.29 * scale, y: 17.38 * scale))
            green.addCurve(to: CGPoint(x: 12 * scale, y: 24 * scale),
                           control1: CGPoint(x: 3.26 * scale, y: 21.3 * scale),
                           control2: CGPoint(x: 7.31 * scale, y: 24 * scale))
            green.closeSubpath()
            context.fill(green, with: .color(Color(hex: 0x34A853)))

            // Yellow
            var yellow = Path()
            yellow.move(to: CGPoint(x: 5.28 * scale, y: 14.24 * scale))
            yellow.addCurve(to: CGPoint(x: 4.9 * scale, y: 12 * scale),
                            control1: CGPoint(x: 5.04 * scale, y: 13.52 * scale),
                            control2: CGPoint(x: 4.9 * scale, y: 12.75 * scale))
            yellow.addCurve(to: CGPoint(x: 5.28 * scale, y: 9.76 * scale),
                            control1: CGPoint(x: 4.9 * scale, y: 11.25 * scale),
                            control2: CGPoint(x: 5.04 * scale, y: 10.48 * scale))
            yellow.addLine(to: CGPoint(x: 5.28 * scale, y: 6.62 * scale))
            yellow.addLine(to: CGPoint(x: 1.29 * scale, y: 6.62 * scale))
            yellow.addCurve(to: CGPoint(x: 0, y: 12 * scale),
                            control1: CGPoint(x: 0.47 * scale, y: 8.24 * scale),
                            control2: CGPoint(x: 0, y: 10.06 * scale))
            yellow.addCurve(to: CGPoint(x: 1.29 * scale, y: 17.38 * scale),
                            control1: CGPoint(x: 0, y: 13.94 * scale),
                            control2: CGPoint(x: 0.47 * scale, y: 15.76 * scale))
            yellow.addLine(to: CGPoint(x: 5.28 * scale, y: 14.24 * scale))
            yellow.closeSubpath()
            context.fill(yellow, with: .color(Color(hex: 0xFBBC05)))

            // Red
            var red = Path()
            red.move(to: CGPoint(x: 12 * scale, y: 4.75 * scale))
            red.addCurve(to: CGPoint(x: 16.6 * scale, y: 6.55 * scale),
                         control1: CGPoint(x: 13.77 * scale, y: 4.75 * scale),
                         control2: CGPoint(x: 15.35 * scale, y: 5.36 * scale))
            red.addLine(to: CGPoint(x: 20.02 * scale, y: 3.13 * scale))
            red.addCurve(to: CGPoint(x: 12 * scale, y: 0),
                         control1: CGPoint(x: 17.95 * scale, y: 1.19 * scale),
                         control2: CGPoint(x: 15.24 * scale, y: 0))
            red.addCurve(to: CGPoint(x: 1.29 * scale, y: 6.62 * scale),
                         control1: CGPoint(x: 7.31 * scale, y: 0),
                         control2: CGPoint(x: 3.26 * scale, y: 2.7 * scale))
            red.addLine(to: CGPoint(x: 5.28 * scale, y: 9.76 * scale))
            red.addCurve(to: CGPoint(x: 12 * scale, y: 4.75 * scale),
                         control1: CGPoint(x: 6.23 * scale, y: 6.91 * scale),
                         control2: CGPoint(x: 8.88 * scale, y: 4.75 * scale))
            red.closeSubpath()
            context.fill(red, with: .color(Color(hex: 0xEA4335)))
        }
        .frame(width: size, height: size)
    }
}
