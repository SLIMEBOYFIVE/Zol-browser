import SwiftUI

struct VirtualMouseView: View {
    /// Called with view-relative coordinates and button state
    var onMove: (_ x: CGFloat, _ y: CGFloat) -> Void
    var onClick: (_ x: CGFloat, _ y: CGFloat, _ down: Bool) -> Void
    var onDismiss: () -> Void

    @State private var cursor = CGPoint(x: 180, y: 280)
    @State private var isDragging = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Transparent interaction area
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                cursor = value.location
                                onMove(cursor.x, cursor.y)
                                if !isDragging {
                                    isDragging = true
                                    onClick(cursor.x, cursor.y, true)
                                }
                            }
                            .onEnded { _ in
                                isDragging = false
                                onClick(cursor.x, cursor.y, false)
                            }
                    )

                // Cursor
                Circle()
                    .fill(Color.accentColor.opacity(0.85))
                    .frame(width: 22, height: 22)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
                    .position(cursor)
                    .allowsHitTesting(false)

                // Controls bar
                VStack {
                    HStack {
                        Text("Virtual Mouse")
                            .font(.caption.weight(.semibold))
                            .padding(6)
                            .background(.ultraThinMaterial, in: Capsule())
                        Spacer()
                        Button(action: onDismiss) {
                            Image(systemName: "xmark.circle.fill")
                                .padding(6)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                    }
                    .padding()
                    Spacer()
                    Text("Drag to move • release to click")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }
            }
        }
    }
}
