import SwiftUI

public struct VastLogoMark: View {
    public init() {}

    public var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height

            var leftBar = Path()
            leftBar.move(to: CGPoint(x: width * 0.04, y: height * 0.1))
            leftBar.addLine(to: CGPoint(x: width * 0.28, y: height * 0.9))
            leftBar.addLine(to: CGPoint(x: width * 0.42, y: height * 0.9))
            leftBar.addLine(to: CGPoint(x: width * 0.18, y: height * 0.1))
            leftBar.closeSubpath()

            var rightBar = Path()
            rightBar.move(to: CGPoint(x: width * 0.58, y: height * 0.1))
            rightBar.addLine(to: CGPoint(x: width * 0.82, y: height * 0.9))
            rightBar.addLine(to: CGPoint(x: width * 0.96, y: height * 0.9))
            rightBar.addLine(to: CGPoint(x: width * 0.72, y: height * 0.1))
            rightBar.closeSubpath()

            var centerBar = Path()
            centerBar.move(to: CGPoint(x: width * 0.32, y: height * 0.55))
            centerBar.addLine(to: CGPoint(x: width * 0.47, y: height * 0.95))
            centerBar.addLine(to: CGPoint(x: width * 0.67, y: height * 0.38))
            centerBar.addLine(to: CGPoint(x: width * 0.52, y: height * 0.38))
            centerBar.addLine(to: CGPoint(x: width * 0.42, y: height * 0.67))
            centerBar.addLine(to: CGPoint(x: width * 0.39, y: height * 0.55))
            centerBar.closeSubpath()

            let foreground = Color.primary
            context.fill(leftBar, with: .color(foreground))
            context.fill(rightBar, with: .color(foreground))
            context.fill(centerBar, with: .color(foreground))
        }
        .aspectRatio(18.0 / 14.0, contentMode: .fit)
    }
}
