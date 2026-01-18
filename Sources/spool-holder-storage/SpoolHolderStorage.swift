import Cadova
import Gridfinity
import Foundation

struct SpoolHolderStorage: Shape3D {
    let makeRectangular: Bool

    var body: any Geometry3D {
        let bottomThickness = 6.0

        bambuSpoolHolder.measuringBounds { spoolHolder, spoolHolderBounds in
            let height = ceil((spoolHolderBounds.size.z + bottomThickness) / Units3D.size.z) * Units3D.size.z
            let simplifiedOutline = outline
                .offset(amount: 1, style: .round)
                .rounded(radius: 1)

            let negative = simplifiedOutline
                .extruded(height: height - bottomThickness, bottomEdge: .fillet(radius: 1))
                .translated(z: bottomThickness)

            if makeRectangular {
                let shapeOffset = Vector3D(x: 10, y: 7)
                Block(size: Units2D(x: 5, y: 4), height: height)
                    .projected { body, outsideShape in
                        body
                            .subtracting {
                                negative.translated(shapeOffset)

                                outsideShape
                                    .subtracting {
                                        simplifiedOutline.translated(shapeOffset.xy)
                                    }
                                    .offset(amount: -9, style: .round)
                                    .rounded(radius: 10)
                                    .extruded(height: height, bottomEdge: .fillet(radius: 10))
                                    .translated(z: bottomThickness)
                            }
                    }
            } else {
                let shapeOffset = Vector3D(x: 10, y: 13)

                BlockSet(grid: [
                    [true,  true,  true,  false, false],
                    [true,  true,  true,  false, false],
                    [false, false, true,  true,  true],
                    [false, true,  true,  true,  false],
                ], height: height)
                .subtracting {
                    negative.translated(shapeOffset)
                }
            }
        }
    }

    @GeometryBuilder2D
    var outline: any Geometry2D {
        bambuSpoolHolder.projected().filled()
            .adding {
                // Space for PTFE tube swivel
                Rectangle(x: 20, y: 32)
                    .cuttingEdgeProfile(.fillet(radius: 5))
                    .aligned(at: .maxX, .centerY)
                    .translated(x: 57, y: 135)
            }
    }

    @GeometryBuilder3D
    var bambuSpoolHolder: any Geometry3D {
        let modelURL = Bundle.module.url(
            forResource: "Spool Holder by Bambu",
            withExtension: "3mf",
            subdirectory: "resources"
        )!
        Import(model: modelURL).separated { components in
            for component in components {
                component.measuringBounds { _, bounds in
                    if bounds.size.x > 100 { component }
                }
            }
        }
        .aligned(at: .min)
    }
}


struct BlockSet<let X: Int, let Y: Int>: Shape3D {
    let grid: InlineArray<Y, InlineArray<X, Bool>>
    let height: Double

    var body: any Geometry3D {
        for row in grid.indices {
            for column in grid[row].indices {
                if grid[row][column] {
                    Union {
                        Block(size: Units2D(x: 1, y: 1), height: height)

                        if column < grid[row].count - 1, grid[row][column + 1] {
                            Block(size: Units2D(x: 2, y: 1), height: height)
                        }

                        if row < grid.count - 1, grid[row + 1][column] {
                            Block(size: Units2D(x: 1, y: 2), height: height)
                        }
                    }
                    .translated(x: Units2D.size.x * Double(column), y: Units2D.size.y * Double(row))
                }

            }
        }
    }
}
