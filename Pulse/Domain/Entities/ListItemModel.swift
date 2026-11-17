import Foundation

struct ListItemModel: Identifiable {
    let id: String
    let icon: String
    let title: String
    let description: String
    let value: String
}

extension ListItemModel {

    static func createMockData(amount: Int) -> [ListItemModel] {
        (1...amount).map { index in
            ListItemModel(
                id: "\(index)",
                icon: icons.randomElement()!,
                title: titles.randomElement()!,
                description: "$\(Int.random(in: 20...300))",
                value: "\(Double.random(in: 0.5...15).formatted(.number.precision(.fractionLength(1)))) km"
            )
        }
    }

    private static let icons = [
        "mappin.and.ellipse",
        "house.fill",
        "briefcase.fill",
        "airplane",
        "fork.knife",
        "building.2.fill",
        "tram.fill",
        "cup.and.saucer.fill",
        "cart.fill",
        "dumbbell.fill"
    ]

    private static let titles = [
        "Home",
        "Office",
        "Starbucks Coffee",
        "Highlands Coffee",
        "Vincom Center",
        "Tan Son Nhat Airport",
        "Pizza 4P's",
        "California Fitness",
        "Emart",
        "Ben Thanh Market"
    ]
}
