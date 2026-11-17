import CoreLocation

func blendDegrees(
    from: CLLocationDirection,
    to: CLLocationDirection,
    factor: Double
) -> CLLocationDirection {
    let fromRadians = from * .pi / 180
    let toRadians = to * .pi / 180

    let sinComponent = (1 - factor) * sin(fromRadians) + factor * sin(toRadians)
    let cosComponent = (1 - factor) * cos(fromRadians) + factor * cos(toRadians)

    return (atan2(sinComponent, cosComponent) * 180 / .pi).normalizedDegrees
}

func lowPassFactor(delta: TimeInterval, timeConstant: TimeInterval) -> Double {
    guard delta > 0, timeConstant > 0 else {
        return 1
    }
    return 1 - exp(-delta / timeConstant)
}
