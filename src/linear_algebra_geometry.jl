"""
    distance_2_points(p::Point, q::Point) -> Norm(v)
Distance between two points
"""
function distance_2_points(p::Point, q::Point)
    v = q - p
    norm(v)
end

"""
    center of gravity(p::Point, q::Point, t) → r
Creates center of gravity of points `p` and `q`using parametric equation of a line
"""
function center_of_gravity(p::Point, q::Point, t)
    v = q - p
    r = p + (t * v)
    # Ensure we return a Point2f type
    return Point2f(r)
end

"""
    barycentric_coord(p::Point, q::Point, r::Point) -> t
Barycentric coordinate (parameter) `t` of the point `r` on the line through `p` and `q`, so that
`r = p + t(q - p)`. It is 0 at `p`, 1 at `q`, and negative on the side of `p` away from `q`
"""
function barycentric_coord(p::Point, q::Point, r::Point)
    v = q - p
    # The dot product, unlike a quotient of lengths, keeps the sign of t
    t = dot(r - p, v) / dot(v, v)
end

"""
    calculate_param_line(p::Point, q::Point, n::Int64) -> Vector{Point2f}
`n` equally spaced points on the line segment from `p` to `q`, both included, using the parametric
equation of a line. `n` must be at least 2.
Pure computational function - no plotting dependencies.
"""
function calculate_param_line(p::Point, q::Point, n::Int64)
    n >= 2 || throw(ArgumentError("n must be at least 2 to include both p and q, got $n"))
    return [center_of_gravity(p, q, t) for t in range(0, 1, length=n)]
end

"""
    plot_param_line(p::Point, q::Point, n::Int64) -> (; points, plot)
Calculate `n` equally spaced points from `p` to `q` with [`calculate_param_line`](@ref) and plot
them on their line. `points` holds the points, `plot` the plot
"""
function plot_param_line(p::Point, q::Point, n::Int64)
    points = calculate_param_line(p, q, n)
    plt = plot(points, legend=false)
    scatter!(plt, points)
    return (; points, plot = plt)
end

"""
    vector_angle_cos(p::Vector, q::Vector) -> cos θ
Calculate cosine of angle between 2 points
"""
function vector_angle_cos(p::Vector, q::Vector)
    s = dot(p, q) / (norm(p) * norm(q))
end

"""
    is_orthogonal(p::Point, q::Point) -> bool
Check if two vectors are is_orthogonal
"""
function is_orthogonal(p::Point, q::Point)
    dot(p, q) == 0
end

"""
    polar_unit(y::Vector) -> Vector{Float64}
Return unit vector in polar form for vector `y`
"""
function polar_unit(y::Vector)
    [(y[1] / norm(y)), (y[2] / norm(y))]
end

"""
    orthproj(v::Vector, w::Vector) -> Vector
Orthogonol projection of vector `w` onto `v`
"""
function orthproj(v::Vector, w::Vector)
    u = (dot(v, w) / norm(v)^2) * v
end

"""
    reflection(v::Vector, w::Vector) -> Vector
The midpoint of the segment from `v` to the reflection of `v` around 'w', is the projection P from 'v'  to the line along 'w' 
"""
function reflection(v::Vector,w::Vector)
    P = orthproj(w,v)
    (2 * P) - v
end

"""
    rotation(θ::Number, v::Vector) -> Vector
    θ : degrees to rotate v
"""
function rotation(θ::Number, v::Vector)
    x′ = (cos(deg2rad(θ)) * v[1]) - (sin(deg2rad(θ)) * v[2])
    y′ = (sin(deg2rad(θ)) * v[1]) + (cos(deg2rad(θ)) * v[2])
    [x′, y′]
end

"""
    point_in_implicit_line(p::Point, q::Point, x::Point) -> Float64
The orthogonal vector α is calculated as:
    v = Vector(q - p)
    α = [v[2], -v[1]]
The implicit equation of the line is:
    α * (x -p) = 0
    a = α[1]
    b = α[2]
    c = -(a * p[1]) - (b * p[2])
Then calculate the distance of point `x` from the line using the formula:
    (a * x[1] + b * x[2] + c) / norm([a, b])
If 0 the point is in the line!
"""
function point_in_implicit_line(p::Point, q::Point, x::Point)
    a = q[2] - p[2]
    b = p[1] - q[1]
    c = -(a * p[1]) - (b * p[2])
    (a * x[1] + b * x[2] + c) / norm([a, b])
end

"""
    parametric_to_implicit_line(p::Point, v::Vector) -> Tuple{Number, Number, Number}
The parametric equation is:
    l : l(t) = p + tv
Use p and v to calculate:
    l : ax1 + bx2 + c = 0.
And return co-efficient as tuple
"""
function parametric_to_implicit_line(p::Point, v::Vector)
    a = -v[2]
    b = v[1]
    c = -(a * p[1]) - (b * p[2])
    (a, b, c)
end

"""
    implicit_to_parametric_line(a::Number, b::Number, c::Number) -> Tuple(Vector, Point)
"""
function implicit_to_parametric_line(a::Number, b::Number, c::Number)
    v = [b, -a]
    if abs(a) > abs(b)
        # the linter gives error on this constructor so shut off lint.call setting
        p = Point(- c / a, 0)
    else
        p = Point(0, -c / b)
    end
    (v, p)
end

"""
    explicit_line(p::Point, q::Point) -> Tuple(Float64, Float64)
The orthogonal vector α is calculated as:
    v = Vector(q -p)
    α = [v[2], -v[1]]
The explicit equation of the line requires slope & intercept
"""
function explicit_line(p::Point, q::Point)
    a = q[2] - p[2]
    b = p[1] - q[1]
    c = -(a * p[1]) - (b * p[2])
    slope = -a / b
    intercept = -c / b
    (slope, intercept)
end

"""
    distance_to_implicit_line(a::Number, b::Number, c::Number, r::Point) -> Float64
"""
function distance_to_implicit_line(a::Number, b::Number, c::Number, r::Point)
    v = [a, b]
    d = ((a * r[1]) + (b * r[2]) + c) / norm(v)
end

"""
    implicit_line_point_normal_form(a::Number, b::Number, c::Number) -> Tuple(RationalRoot, RationalRoot, RationalRoot)
"""
function implicit_line_point_normal_form(a::Number, b::Number, c::Number)
    v = [a, b]
    â = a/RationalRoot(norm(v))
    b̂ = b/RationalRoot(norm(v))
    ĉ = c/RationalRoot(norm(v))
    (â, b̂, ĉ)
end

"""
    distance_to_pnf_implicit_line(â::RationalRoot, b̂::RationalRoot, ĉ::RationalRoot, r::Point) -> Float64
"""
function distance_to_pnf_implicit_line(â::RationalRoot, b̂::RationalRoot, ĉ::RationalRoot, r::Vector)
    d = ((â * r[1]) + (b̂ * r[2]) + ĉ)
end

"""
    distance_to_parametric_line(p::Point, v::Vector, r::Point) -> Float64
Definition of the line:
   l = p + tv
"""
function distance_to_parametric_line(p::Point, v::Vector, r::Point)
    # calculate the vector from p to r
    w = Vector(r - p)
    # calculate cos(α)
    #cosα = dot(v,w) / (norm(v) * norm(w)) previously defined as function
    cosα = vector_angle_cos(v,w)
    # distance = length of w * sin(α) which is sqrt of 1 - cos(α) squared
    d = norm(w) * sqrt(1 - (cosα ^ 2))
end

"""
    foot_of_line(P::Point, v::Vector, R::Point, r::Bool = false) -> Tuple(Point, Float64)
Definition of the line:
   l = P + tv
Return the foot Q: the point on l closest to R
Return the signed distance from P to Q along l, `(v ⋅ (R - P)) / ‖v‖`
If `r` is `true`, both are rounded to 3 digits
"""
function foot_of_line(P::Point, v::Vector, R::Point,  r::Bool = false )
    # calculate the vector from P to R
    w = Vector(R - P)
    t = dot(v, w) / norm(v)^2
    # calculate foot
    Q = Point(P + t*v)
    # calculate signed distance from P to the foot
    d = dot(v, w) / norm(v)
    if r
        (round.(Q, digits = 3), round(d, digits=3))
    else
        (Q, d)
    end
end

"""
    foot_of_line(A::Point, B::Point, r::Bool = false) -> Tuple(Point, Float64, Float64, Tuple(Point,Point,Point,Point))
The parallelogram with one vertex at the origin and sides A and B.
Its base is the line through the origin along B:
   l = tB
Using the original `foot_of_line` and some additional calculations
Return the foot of A on l (the point on l closest to A) == t[1]
Return the perpendicular distance from A to l (the height) == t[2]
Return the area of the parallelogram, height * ‖B‖ == |det(A, B)| == t[3]
Return the vertices of the parallelogram (origin, A, B, A + B) == t[4]
If `r` is `true`, the foot, height and area are rounded to 3 digits
"""
function foot_of_line(A::Point, B::Point, r::Bool = false)
    Z = Point{2,Int64}(0,0)
    # the base: the vector from the origin to B
    v = Vector(B - Z)
    # the other side: the vector from the origin to A
    w = Vector(A - Z)
    # foot of A on the base line
    Q, _ = foot_of_line(Z, v, A, false)
    # height: perpendicular distance from A to its foot
    h = norm(Vector(A - Q))
    # calculate area of parallelogram - height * base
    a = h * norm(v)
    # calculate points of Parallelogram
    PL = (Z, A, B, Point{2,Float64}(v + w))
    if r
        (round.(Q, digits = 3), round(h, digits = 3), round(a, digits = 3), PL)
    else
        (Q, h, a, PL)
    end
end

"""
    intersection_2_parametric_lines(v::Vector, w::Vector, p::Point, q::Point) -> Vector
l₁ = p + tv
l₂ = q + sw
intersection: p + t̂v = q + ŝw
The solution is a system of 2 equations in two unknowns expressed in equation:
    `t̂*v - ŝ*w  = q - p`
"""
function intersection_2_parametric_lines(v::Vector, w::Vector, p::Point, q::Point)
    # calculate the vector of RHS of the solution equation
    b = Vector(q - p)
    # build the matrix of the LHS of the solution equation
    A = [v[1] -w[1]; v[2] -w[2]]
    # solve the system using left division of the matrix by the vector
    A\b
end

"""
    intersection_2_implicit_lines(a₁::Number, b₁::Number, c₁::Number, a₂::Number, b₂::Number, c₂::Number) -> Vector
l₁: a₁x̂₁ + b₁x̂₂ + c₁ = 0
l₂: a₂x̂₁ + b₂x̂₂ + c₂ = 0
Solve for x̂₁ and x̂₂ which is the intersection point
"""
function intersection_2_implicit_lines(a₁::Number, b₁::Number, c₁::Number, a₂::Number, b₂::Number, c₂::Number)
    # calculate the c vector
    b = [-c₁, -c₂]
    # build the A matrix from a's and b's
    A = [a₁ b₁; a₂ b₂]
    # solve the system using left division of the matrix by the vector
    A\b
end
"""
    rationalize(x::Number; sigdigits=16) -> Rational(Number)
Rationalize a number to a rational number
"""
function rationalize(x; sigdigits=16)
    return Int(round(x * 10^(sigdigits - 1), digits=0)) // 10^(sigdigits - 1)
end