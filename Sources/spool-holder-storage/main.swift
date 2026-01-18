import Foundation
import Cadova
import Gridfinity

await Project(packageRelative: "Models") {
    Metadata(
        title: "Spool Holder Storage",
        description: "Gridfinity storage for Bambu spool holders",
        author: "Tomas Wincent Franzén",
        license: "MIT"
    )
    Environment {
        $0.tolerance = 0.2
        $0.circularOverhangMethod = .bridge
    }

    await Model("Spool holder storage, minimal") {
        SpoolHolderStorage(makeRectangular: false)
    }

    await Model("Spool holder storage, rectangular") {
        SpoolHolderStorage(makeRectangular: true)
    }
}
