//
//  MagnitudeBadge.swift
//  EarthquakeAlerts
//
//  Color-coded magnitude badge used across feed, map, and detail.
//

import SwiftUI

struct MagnitudeBadge: View {
    let magnitude: Double
    var size: CGFloat = 54

    private var category: MagnitudeCategory { MagnitudeCategory(magnitude: magnitude) }

    var body: some View {
        VStack(spacing: 0) {
            Text(Format.magnitude(magnitude))
                .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text("MAG")
                .font(.system(size: size * 0.15, weight: .semibold))
                .opacity(0.8)
        }
        .foregroundStyle(.white)
        .frame(width: size, height: size)
        .background(
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(category.color.gradient)
        )
        .accessibilityElement()
        .accessibilityLabel("Magnitude \(Format.magnitude(magnitude)), \(category.rawValue)")
    }
}

#Preview {
    HStack {
        MagnitudeBadge(magnitude: 1.8)
        MagnitudeBadge(magnitude: 3.4)
        MagnitudeBadge(magnitude: 5.2)
        MagnitudeBadge(magnitude: 6.7)
        MagnitudeBadge(magnitude: 7.9)
    }
    .padding()
}
