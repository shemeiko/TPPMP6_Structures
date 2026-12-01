import Foundation

enum CoordinateSystem {
    case cartesian
    case polar
}

struct CartesianPoint {
    private(set) var x: Double = 0
    private(set) var y: Double = 0

    init(x: Double = 0, y: Double = 0) {
        self.x = x
        self.y = y
    }
}

struct PolarPoint {
    private(set) var radius: Double = 0
    private(set) var angle: Double = 0

    init(radius: Double = 0, angle: Double = 0) {
        self.radius = radius
        self.angle = angle
    }
}

struct Point {
    private(set) var cartesian: CartesianPoint = CartesianPoint()
    private(set) var polar: PolarPoint = PolarPoint()

    var x: Double { return cartesian.x }
    var y: Double { return cartesian.y }
    var radius: Double { return polar.radius }
    var angle: Double { return polar.angle }

    init() {}

    init(x: Double, y: Double) {
        let values = Point.polarValues(x: x, y: y)
        self.cartesian = CartesianPoint(x: x, y: y)
        self.polar = PolarPoint(radius: values.radius, angle: values.angle)
    }

    init(radius: Double, angle: Double) {
        let normalized = Point.normalize(radius: radius, angle: angle)
        let values = Point.cartesianValues(radius: normalized.radius, angle: normalized.angle)
        self.cartesian = CartesianPoint(x: values.x, y: values.y)
        self.polar = PolarPoint(radius: normalized.radius, angle: normalized.angle)
    }

    mutating func move(toX x: Double, y: Double) {
        self = Point(x: x, y: y)
    }
    
    mutating func move(toRadius radius: Double, angle: Double) {
        self = Point(radius: radius, angle: angle)
    }

    func description(in system: CoordinateSystem = .cartesian) -> String {
        switch system {
        case .cartesian:
            return String(format: "(x: %.2f; y: %.2f)", x, y)
        case .polar:
            return String(format: "(radius: %.2f; angle: %.2f°)", radius, angle)
        }
    }

    private static func clean(_ value: Double) -> Double {
        return abs(value) < 1e-12 ? 0 : value
    }

    private static func normalize(radius: Double, angle: Double) -> (radius: Double, angle: Double) {
        var r = radius
        var a = angle
        if r < 0 {
            r = -r
            a += 180
        }
        a = a.truncatingRemainder(dividingBy: 360)
        if a < 0 { a += 360 }
        return (clean(r), clean(a))
    }

    private static func polarValues(x: Double, y: Double) -> (radius: Double, angle: Double) {
        let r = (x * x + y * y).squareRoot()
        if r == 0 { return (0, 0) }
        var a = atan2(y, x) * 180 / Double.pi
        if a < 0 { a += 360 }
        return (clean(r), clean(a))
    }

    private static func cartesianValues(radius: Double, angle: Double) -> (x: Double, y: Double) {
        let radians = angle * Double.pi / 180
        return (clean(radius * cos(radians)), clean(radius * sin(radians)))
    }
}

extension Point {
    static func distance(from first: Point, to second: Point) -> Double {
        let dx = second.x - first.x
        let dy = second.y - first.y
        return (dx * dx + dy * dy).squareRoot()
    }
}

struct CartesianCoordinates {
    var x: Double
    var y: Double
}

struct PolarCoordinates {
    var radius: Double
    var angle: Double   // у градусах
}

extension Point {
    init(cartesian coordinates: CartesianCoordinates) {
        self.init(x: coordinates.x, y: coordinates.y)
    }

    init(polar coordinates: PolarCoordinates) {
        self.init(radius: coordinates.radius, angle: coordinates.angle)
    }
}

extension Point {
    static func makePoint(x: Double, y: Double) -> Point {
        return Point(x: x, y: y)
    }

    static func makePoint(radius: Double, angle: Double) -> Point {
        return Point(radius: radius, angle: angle)
    }

    static func makePoint(cartesian coordinates: CartesianCoordinates) -> Point {
        return Point(cartesian: coordinates)
    }

    static func makePoint(polar coordinates: PolarCoordinates) -> Point {
        return Point(polar: coordinates)
    }
}

var p = Point(x: 3, y: 4)
print("Декартова:", p.description(), "→ полярна:", p.description(in: .polar))

let q = Point(radius: 2, angle: 90)
print("Полярна:", q.description(in: .polar), "→ декартова:", q.description())

p.move(toX: -1, y: 1)
print("Після move(toX:y:):", p.description(), "/", p.description(in: .polar))
p.move(toRadius: 10, angle: 30)
print("Після move(toRadius:angle:):", p.description(), "/", p.description(in: .polar))

let a = Point(x: 0, y: 0)
let b = Point(x: 3, y: 4)
print("Відстань між \(a.description()) та \(b.description()):", Point.distance(from: a, to: b))

let c1 = Point(cartesian: CartesianCoordinates(x: 1, y: 1))
let c2 = Point(polar: PolarCoordinates(radius: 5, angle: 180))
print("Point(cartesian:)", c1.description(), "/", c1.description(in: .polar))
print("Point(polar:)", c2.description(), "/", c2.description(in: .polar))

let f1 = Point.makePoint(x: 2, y: 2)
let f2 = Point.makePoint(radius: 1, angle: 45)
let f3 = Point.makePoint(cartesian: CartesianCoordinates(x: -3, y: 0))
let f4 = Point.makePoint(polar: PolarCoordinates(radius: 3, angle: 270))
print("makePoint(x:y:)", f1.description())
print("makePoint(radius:angle:)", f2.description(in: .polar))
print("makePoint(cartesian:)", f3.description(in: .polar))
print("makePoint(polar:)", f4.description())
