using Luxor, Colors

function starpoly(p, n)
    for i in range(0, 1, n)
        pt = last(polyportion(p, i))
        sethue(Oklch(0.99, 0.1, rand(1:360)))
        star(pt + Point(rand(-15:15, 2)...), rand(3:9), rand(5:7), 0.3, rand() * 2π, :fill)
    end
end 

sphere = readsvg(dirname(dirname(pathof(Astro))) * "/docs/src/assets/spherical.svg")

Drawing(600, 600, dirname(dirname(pathof(Astro))) * "/docs/src/assets/logo.svg")
origin()

squircle(O, 296, 296, rt = 0.25, action = :path)
sethue("black")
fillpath()
squircle(O, 296, 296, rt = 0.25, action = :path)
squircle(O, 280, 280, rt = 0.25, reversepath = true, action = :path)
clip()
tiles = Tiler(600, 600, 2, 2, margin = 0)
for (pos, n) in tiles
    sethue([Luxor.julia_red, Luxor.julia_green, Luxor.julia_blue, Luxor.julia_purple][mod1(n, 4)])
    box(pos, tiles.tilewidth, tiles.tilewidth, :fill)
end
clipreset()

squircle(O, 280, 280, rt = 0.25, :clip)

sethue(0, 0, 0.2)
paint()

# stars
@layer begin
    pts = randompointarray(BoundingBox() * 0.8, 150)
    sethue(0.8, 0.7, 0.6)
    for pt in pts
        s = rand(20:45)
        squircle(pt, s, s, rt = 7, :fill)
    end
end


# zodiac sign
@layer begin
    setopacity(0.2)
    sethue(0.8, 0.9, 0.9)
    fontsize(500)
    fontface("GEZodiac")
    text("o", O, halign=:center, valign=:middle)
end

# moon phase
@layer begin
    moonlocation = polar(60, deg2rad(210))
    translate(moonlocation)
    rotate(-deg2rad(30))
    c1 = ngon(O, 140, 64, vertices = true)
    c2 = ngon(O + (50, 50), 140, 64, vertices = true)
    poly(c1, :fill)
    sethue(0.8, 0.7, 0.3)
    moon = first(polydifference(c1, c2))
    poly(moon, :fillpreserve, close = true)
    sethue("white")
    setopacity(0.05)
    for i in 1:3:30
        setline(i)
        strokepreserve()
    end
end

# stardust
@layer begin
    #translate(150, 0)
    rotate(π/2)
    p = spiral(300, -0.1, action=:none, period=20π, log=true, vertices=true)
    starpoly(p, 100)
end

# planet julia
@layer begin
    translate(300, 200)
    scale(0.3)
    placeimage(sphere, O, centered=true)
end

# red grid
@layer begin
    sethue("red")
    setopacity(0.35)
    R = 20
    L = 20
    for r in 10:R:280
        for θ in range(0, 2π - 2π / L, length = L)
            sector(O, r, r + R, θ, θ + 2π / L, :stroke)
        end
    end
end


clipreset()
finish()
preview()
