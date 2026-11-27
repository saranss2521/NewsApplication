//
//  CustomTopCornersShape.swift
//  NewsApp
//
//  Created by AITech on 18/09/26.
//

import SwiftUI

struct CustomTopCornersShape: Shape {

    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let width = rect.width
        let height = rect.height

        // Start at bottom-left
        path.move(to: CGPoint(x: 0, y: height))

        // Left edge
        path.addLine(
            to: CGPoint(x: 0, y: radius)
        )

        // Top-left rounded corner
        path.addQuadCurve(
            to: CGPoint(x: radius, y: 0),
            control: CGPoint(x: 0, y: 0)
        )

        // Top edge
        path.addLine(
            to: CGPoint(x: width - radius, y: 0)
        )

        // Top-right rounded corner
        path.addQuadCurve(
            to: CGPoint(x: width, y: radius),
            control: CGPoint(x: width, y: 0)
        )

        // Right edge
        path.addLine(
            to: CGPoint(x: width, y: height)
        )

        // Bottom edge
        path.addLine(
            to: CGPoint(x: 0, y: height)
        )

        path.closeSubpath()

        return path
    }
}
