import AppIntents

struct OpenAppIntent: OpenIntent {
    static let title: LocalizedStringResource = "Open Ruddarr"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Tab", default: .movies)
    var target: TabItem.Openable

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$target)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        dependencies.router.moviesPath = .init()
        dependencies.router.seriesPath = .init()

        dependencies.router.selectedTab = target.tab

        return .result()
    }
}

@AppIntent(schema: .system.search)
struct SearchMovieIntent: ShowInAppSearchResultsIntent {
    static let title: LocalizedStringResource = "Look Up Movie"
    static let description = IntentDescription("Open Ruddarr to search Radarr for a movie by title, TMDB ID, or IMDb ID.")

    static var searchScopes: [StringSearchScope] {
        [.movies]
    }

    var criteria: StringSearchCriteria

    static var parameterSummary: some ParameterSummary {
        Summary("Look up \(\.$criteria) in Ruddarr")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let query = criteria.term.trimmed()

        dependencies.quickActions.openMovieSearch(query)

        let dialog: IntentDialog = query.isEmpty
            ? "Opening movie search in Ruddarr."
            : "Searching movies for \(query) in Ruddarr."

        return .result(dialog: dialog)
    }
}

struct SearchSeriesIntent: AppIntent {
    static let title: LocalizedStringResource = "Search for TV Series"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Title")
    var name: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Search for TV series with \(\.$name)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        var query: String = ""

        if let seriesTitle = name, !seriesTitle.isEmpty {
            query = seriesTitle.trimmed()
        }

        dependencies.router.seriesPath = .init()

        try? await Task.sleep(for: .milliseconds(50))

        dependencies.router.seriesPath.append(
            SeriesPath.search(query)
        )

        dependencies.router.selectedTab = .series

        return .result()
    }
}
