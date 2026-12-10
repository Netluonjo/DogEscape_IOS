import Foundation

enum LevelRepository {
    static let outfits: [DogOutfit] = [
        DogOutfit(id: "none", name: "Mặc định", emoji: "🐶", cost: 0),
        DogOutfit(id: "bowtie", name: "Nơ đỏ", emoji: "🎀", cost: 80),
        DogOutfit(id: "glasses", name: "Kính ngầu", emoji: "🕶️", cost: 120),
        DogOutfit(id: "detective", name: "Mũ thám tử", emoji: "🕵️", cost: 180),
        DogOutfit(id: "crown", name: "Vương miện", emoji: "👑", cost: 300, pawClubFree: true)
    ]

    static let trails: [TrailEffect] = [
        TrailEffect(id: "paw", name: "Dấu chân", emoji: "🐾", cost: 0),
        TrailEffect(id: "sparkle", name: "Lấp lánh", emoji: "✨", cost: 100),
        TrailEffect(id: "heart", name: "Trái tim", emoji: "💖", cost: 150),
        TrailEffect(id: "rainbow", name: "Cầu vồng", emoji: "🌈", cost: 250)
    ]

    private static func parseGrid(
        levelNumber: Int,
        title: String,
        rowsData: [String],
        guards: [GuardEntity],
        rewardDogName: String,
        rewardDogBreed: String
    ) -> PuzzleLevel {
        let rows = rowsData.count
        let cols = rowsData.first?.count ?? 0
        var start = GridPos(row: 0, col: 0)
        var exit = GridPos(row: 0, col: 0)
        var coins = Set<GridPos>()

        let grid: [[CellType]] = rowsData.enumerated().map { r, line in
            Array(line).enumerated().map { c, ch in
                let pos = GridPos(row: r, col: c)
                switch ch {
                case "#":
                    return .wall
                case "E":
                    exit = pos
                    return .exit
                case "T":
                    return .trap
                case "S":
                    start = pos
                    return .empty
                case "C":
                    coins.insert(pos)
                    return .empty
                default:
                    return .empty
                }
            }
        }

        return PuzzleLevel(
            number: levelNumber,
            title: title,
            rows: rows,
            cols: cols,
            grid: grid,
            startPos: start,
            exitPos: exit,
            initialGuards: guards,
            initialCoins: coins,
            rewardDogName: rewardDogName,
            rewardDogBreed: rewardDogBreed
        )
    }

    static let levels: [PuzzleLevel] = [
        parseGrid(
            levelNumber: 1,
            title: "Phòng Khởi Đầu",
            rowsData: [
                "#######",
                "#S.C..#",
                "#.##.##",
                "#..C..#",
                "##.#.##",
                "#....E#",
                "#######"
            ],
            guards: [
                GuardEntity(
                    id: 1,
                    waypoints: [
                        GridPos(row: 3, col: 1), GridPos(row: 3, col: 2),
                        GridPos(row: 3, col: 3), GridPos(row: 3, col: 4), GridPos(row: 3, col: 5)
                    ]
                )
            ],
            rewardDogName: "Milo",
            rewardDogBreed: "Corgi"
        ),
        parseGrid(
            levelNumber: 2,
            title: "Hành Lang Bảo Vệ",
            rowsData: [
                "#######",
                "#S..#E#",
                "#.#.#.#",
                "#C...C#",
                "#.#T#.#",
                "#..C..#",
                "#######"
            ],
            guards: [
                GuardEntity(
                    id: 1,
                    waypoints: [
                        GridPos(row: 3, col: 1), GridPos(row: 3, col: 2),
                        GridPos(row: 3, col: 3), GridPos(row: 3, col: 4), GridPos(row: 3, col: 5)
                    ]
                ),
                GuardEntity(
                    id: 2,
                    waypoints: [
                        GridPos(row: 5, col: 5), GridPos(row: 5, col: 4),
                        GridPos(row: 5, col: 3), GridPos(row: 5, col: 2), GridPos(row: 5, col: 1)
                    ]
                )
            ],
            rewardDogName: "Luna",
            rewardDogBreed: "Poodle"
        ),
        parseGrid(
            levelNumber: 3,
            title: "Kho Chứa Bí Mật",
            rowsData: [
                "########",
                "#S.#..E#",
                "#..#.#.#",
                "#C...#C#",
                "##T#.#.#",
                "#..C...#",
                "#.#.##.#",
                "########"
            ],
            guards: [
                GuardEntity(
                    id: 1,
                    waypoints: [
                        GridPos(row: 3, col: 1), GridPos(row: 3, col: 2),
                        GridPos(row: 3, col: 3), GridPos(row: 3, col: 4)
                    ]
                ),
                GuardEntity(
                    id: 2,
                    waypoints: [
                        GridPos(row: 5, col: 6), GridPos(row: 5, col: 5),
                        GridPos(row: 5, col: 4), GridPos(row: 5, col: 3), GridPos(row: 5, col: 2)
                    ]
                )
            ],
            rewardDogName: "Rex",
            rewardDogBreed: "Husky"
        ),
        parseGrid(
            levelNumber: 4,
            title: "Bẫy Rập Tầng Hầm",
            rowsData: [
                "########",
                "#S..T.E#",
                "#.##.#.#",
                "#C..C..#",
                "#.#T##.#",
                "#..C...#",
                "#.##.#C#",
                "########"
            ],
            guards: [
                GuardEntity(
                    id: 1,
                    waypoints: [
                        GridPos(row: 3, col: 1), GridPos(row: 3, col: 2),
                        GridPos(row: 3, col: 3), GridPos(row: 3, col: 4),
                        GridPos(row: 3, col: 5), GridPos(row: 3, col: 6)
                    ]
                ),
                GuardEntity(
                    id: 2,
                    waypoints: [
                        GridPos(row: 5, col: 1), GridPos(row: 5, col: 2),
                        GridPos(row: 5, col: 3), GridPos(row: 5, col: 4),
                        GridPos(row: 5, col: 5), GridPos(row: 5, col: 6)
                    ]
                )
            ],
            rewardDogName: "Mochi",
            rewardDogBreed: "Shiba Inu"
        ),
        parseGrid(
            levelNumber: 5,
            title: "Đại Sảnh Tự Do",
            rowsData: [
                "########",
                "#S.#C.E#",
                "#..#.#.#",
                "#C..T..#",
                "##.#.#.#",
                "#C...C.#",
                "#.#T##.#",
                "########"
            ],
            guards: [
                GuardEntity(
                    id: 1,
                    waypoints: [
                        GridPos(row: 3, col: 1), GridPos(row: 3, col: 2), GridPos(row: 3, col: 3)
                    ]
                ),
                GuardEntity(
                    id: 2,
                    waypoints: [
                        GridPos(row: 5, col: 6), GridPos(row: 5, col: 5),
                        GridPos(row: 5, col: 4), GridPos(row: 5, col: 3),
                        GridPos(row: 5, col: 2), GridPos(row: 5, col: 1)
                    ]
                ),
                GuardEntity(
                    id: 3,
                    waypoints: [
                        GridPos(row: 2, col: 6), GridPos(row: 3, col: 6),
                        GridPos(row: 4, col: 6), GridPos(row: 5, col: 6)
                    ]
                )
            ],
            rewardDogName: "Coco",
            rewardDogBreed: "Beagle"
        )
    ]
}
