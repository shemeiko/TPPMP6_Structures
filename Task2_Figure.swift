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
    var angle: Double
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

enum FigureType: String {
    case empty = "Порожня фігура"
    case point = "Точка"
    case line = "Відрізок"
    case triangle = "Трикутник"
    case quadrilateral = "Чотирикутник"
    case polygon = "Багатокутник"

    init(pointCount: Int) {
        switch pointCount {
        case 0: self = .empty
        case 1: self = .point
        case 2: self = .line
        case 3: self = .triangle
        case 4: self = .quadrilateral
        default: self = .polygon
        }
    }
}

struct Figure {
    private(set) var points: [Point]

    let type: FigureType

    init(points: [Point]) {
        self.points = points
        self.type = FigureType(pointCount: points.count)
    }

    init(_ points: Point...) {
        self.init(points: points)
    }

    subscript(index: Int) -> Point? {
        guard index >= 0 && index < points.count else { return nil }
        return points[index]
    }
}

extension Figure {

    static func area(of figure: Figure) -> Double {
        let pts = figure.points
        let n = pts.count
        guard n >= 3 else { return 0 }

        var sum = 0.0
        for i in 0..<n {
            let current = pts[i]
            let next = pts[(i + 1) % n]
            sum += current.x * next.y - next.x * current.y
        }
        return abs(sum) / 2
    }

    static func perimeter(of figure: Figure) -> Double {
        let pts = figure.points
        let n = pts.count
        guard n >= 2 else { return 0 }
        if n == 2 { return Point.distance(from: pts[0], to: pts[1]) }

        var sum = 0.0
        for i in 0..<n {
            sum += Point.distance(from: pts[i], to: pts[(i + 1) % n])
        }
        return sum
    }

    var area: Double {
        return Figure.area(of: self)
    }

    var perimeter: Double {
        return Figure.perimeter(of: self)
    }
}

let figures: [Figure] = [
    Figure(points: []),
    Figure(Point(x: 1, y: 1)),
    Figure(Point(x: 0, y: 0), Point(x: 3, y: 4)),
    Figure(Point(x: 0, y: 0), Point(x: 4, y: 0), Point(x: 0, y: 3)),
    Figure(points: [Point(x: 0, y: 0), Point(x: 4, y: 0), Point(x: 4, y: 4), Point(x: 0, y: 4)]),
    Figure(Point(x: 0, y: 0), Point(x: 4, y: 0), Point(x: 5, y: 3), Point(x: 2, y: 5), Point(x: -1, y: 3))
]

for figure in figures {
    print("Тип: \(figure.type.rawValue), точок: \(figure.points.count), "
        + String(format: "площа: %.2f, периметр: %.2f", figure.area, figure.perimeter))
}

let triangle = figures[3]
if let p = triangle[1] {
    print("triangle[1] =", p.description())
}
print("triangle[10] =", triangle[10] == nil ? "nil (поза межами)" : "є")

print("Figure.area(of:) =", Figure.area(of: triangle), "| Figure.perimeter(of:) =", Figure.perimeter(of: triangle))
