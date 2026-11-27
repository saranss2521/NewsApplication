import Foundation

#if DEBUG
public struct PreviewData {
    public static let sampleArticle1 = Article(
        id: 28001,
        title: "Alexander wears modified helmet in road races",
        url: "https://spacenews.com/alexander-wears-modified-helmet/",
        imageUrl: "https://images.unsplash.com/photo-1517976487541-0f4614216892?q=80&w=1200&auto=format&fit=crop",
        newsSite: "CNN Indonesia",
        summary: "As a tech department, we're usually pretty good at spotting tech that's out of the ordinary. During time trials we're used to seeing new aero innovation, and while there are certainly aero tricks used in road stages, they are harder to spot.\n\nA case in point, throughout the Volta ao Algarve, Alexander Kristoff has been wearing an old discontinued time trial helmet, complete with visor removed, in the road stages with his team.",
        publishedAt: Date().addingTimeInterval(-21600), // 6 hours ago
        featured: true,
        launches: [
            LaunchInfo(launchId: "c29e2f42-4f05-4c07-b286-630e20e89033", provider: "Sports & Aero")
        ]
    )

    public static let sampleArticle2 = Article(
        id: 28002,
        title: "What Training Do Volleyball Players Need?",
        url: "https://spacenews.com/volleyball-training-athletics/",
        imageUrl: "https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?q=80&w=1200&auto=format&fit=crop",
        newsSite: "McKindney",
        summary: "Volleyball players require a blend of explosive power, high vertical jump agility, and cardiovascular endurance to sustain intense rallies during competition.",
        publishedAt: Date().addingTimeInterval(-86400 * 2), // 2 days ago
        featured: false
    )

    public static let sampleArticle3 = Article(
        id: 28003,
        title: "Secondary school places: When do parents find out?",
        url: "https://spacenews.com/secondary-school-allocation-guide/",
        imageUrl: "https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop",
        newsSite: "Rosemary",
        summary: "Parents across the country will learn this week which secondary school their children have been allocated for the upcoming academic year.",
        publishedAt: Date().addingTimeInterval(-86400 * 3),
        featured: false
    )

    public static let sampleArticle4 = Article(
        id: 28004,
        title: "SpaceX Prepares Starship Flight 4 For Orbital Reentry Test",
        url: "https://spacenews.com/spacex-starship-flight-4-preparations/",
        imageUrl: "https://images.unsplash.com/photo-1516849841032-87cbac4d88f7?q=80&w=1200&auto=format&fit=crop",
        newsSite: "SpaceNews",
        summary: "SpaceX is conducting final thermal tile inspections and booster static fires at Starbase, Texas, ahead of the fourth integrated Starship flight test aimed at testing controlled ship atmospheric reentry.",
        publishedAt: Date().addingTimeInterval(-3600 * 12),
        featured: true,
        launches: [
            LaunchInfo(launchId: "starship-flight-4", provider: "SpaceX")
        ]
    )

    public static let sampleArticles: [Article] = [
        sampleArticle1,
        sampleArticle2,
        sampleArticle3,
        sampleArticle4
    ]
}
#endif
