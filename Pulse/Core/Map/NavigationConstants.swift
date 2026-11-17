//
//  NavigationConstants.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/8/26.
//

import CoreLocation
import MapKit
import QuartzCore
import SwiftUI

enum NavigationConstants: Sendable {
    /// Minimum speed required to prefer GPS course over compass heading.
    static let courseMinSpeed: CLLocationSpeed = 2.0

    /// Speed below which compass heading becomes the preferred heading source.
    /// The gap between this and `courseMinSpeed` provides hysteresis.
    static let compassMaxSpeed: CLLocationSpeed = 1.0

    /// Maximum accepted horizontal GPS accuracy in meters.
    static let maxHorizontalAccuracy: CLLocationAccuracy = 100

    /// Maximum age of a GPS location fix in seconds.
    static let maxLocationAge: TimeInterval = 5

    /// Smoothing factor applied to raw compass heading updates.
    static let compassSmoothing: Double = 0.15

    /// Minimum speed required to enable dead reckoning.
    static let deadReckoningMinSpeed: CLLocationSpeed = 0.5

    /// Maximum time allowed for dead-reckoning extrapolation.
    static let deadReckoningMaxLookahead: TimeInterval = 3.0

    /// Position filter time constant in seconds.
    static let positionTimeConstant: TimeInterval = 0.35

    /// Heading filter time constant in seconds.
    static let headingTimeConstant: TimeInterval = 0.30

    /// Allowed camera pitch range.
    static let pitchRange: ClosedRange<CGFloat> = 0...90

    /// Position and camera transition smoothing time constant in seconds.
    static let focusTimeConstant: TimeInterval = 0.6

    /// Target pitch used when handing camera control to system follow.
    static let systemFollowPitch: CGFloat = 0

    /// Smoothing time constant used during camera handoff.
    static let handoffTimeConstant: TimeInterval = 0.3

    /// Pitch tolerance used to determine when camera handoff is complete.
    static let handoffPitchTolerance: CGFloat = 2.0

    /// Ratio used to shift the camera center ahead of the user's position.
    static let lookAheadRatio: Double = 0.15

    /// Preferred camera frame-rate range.
    static let cameraFrameRate: (minimum: Float, maximum: Float) = (30, 60)

    /// Camera distance used by the system-follow mode.
    static let systemFollowDistance: CLLocationDistance = 7_000

    /// Duration of the camera handoff animation.
    static let handoffAnimationDuration: TimeInterval = 0.4
}
